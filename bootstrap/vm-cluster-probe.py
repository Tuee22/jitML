#!/usr/bin/env python3
"""Finite explicit Linux Kind observation with pre-start and kernel admission."""
import argparse
from fractions import Fraction
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import signal
import subprocess
import sys
import tarfile
import time

spec = importlib.util.spec_from_file_location("lifecycle", Path(__file__).with_name("vm-lifecycle-probe.py"))
lifecycle = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lifecycle)
lifecycle.PROFILE = PROFILE = "jitml-kind-probe"
Refusal = lifecycle.Refusal
GIB = lifecycle.GIB
NODE_MEMORY = 3 * GIB
NODE_PIDS = 2048
NODE_IMAGE = "kindest/node:v1.34.0"
BUSYBOX = "busybox:1.37.0"
NAMES = ["vm-cluster-probe.sh", "vm-cluster-probe.py", "test-vm-cluster-probe.py", "vm-lifecycle-probe.py"]


def producer_identity(root):
    digest = hashlib.sha256(b"jitml-cluster-probe-code-v1\0")
    for name in NAMES:
        path = root / "bootstrap" / name
        if path.is_symlink() or not path.is_file() or not 0 < path.stat().st_size <= 2 * 1024 ** 2:
            raise Refusal("unsafe cluster producer input: " + name)
        data = path.read_bytes().replace(b"\r\n", b"\n")
        digest.update(name.encode() + b"\0" + str(len(data)).encode() + b"\0" + data + b"\0")
    return digest.hexdigest()


def profile_is_absent(raw):
    try:
        entries = [json.loads(line) for line in raw.splitlines() if line.strip()]
        if any(not isinstance(entry, dict) or not isinstance(entry.get("name"), str) for entry in entries):
            raise ValueError("profile identity missing")
        names = [entry["name"] for entry in entries]
        if any(not name or name != name.strip() for name in names):
            raise ValueError("empty or padded profile identity")
        if len(set(names)) != len(names):
            raise ValueError("duplicate profile identities")
        return PROFILE not in names
    except (ValueError, TypeError) as error:
        raise Refusal("profile absence reader incomplete: " + repr(error)) from error


def quantity(text):
    match = re.fullmatch(r"([0-9]+)(Ki|Mi|Gi|m)?", text)
    if not match:
        raise Refusal("unsupported observed resource quantity: " + text)
    return Fraction(int(match[1])) * {None: 1, "Ki": 1024, "Mi": 1024 ** 2, "Gi": GIB, "m": Fraction(1, 1000)}[match[2]]


def archive_config_identity(path, reference, platform):
    with tarfile.open(path) as archive:
        def read(name):
            member = archive.getmember(name)
            if not member.isfile() or not 0 < member.size <= 65536:
                raise Refusal("image archive metadata is not a bounded regular file")
            return archive.extractfile(member).read()
        manifest = json.loads(read("manifest.json"))
        if not isinstance(manifest, list) or len(manifest) != 1 or reference not in manifest[0]["RepoTags"]:
            raise Refusal("image archive does not identify the prepared single image")
        name = manifest[0]["Config"]
        match = re.fullmatch(r"(?:blobs/sha256/([0-9a-f]{64})|([0-9a-f]{64})\.json)", name)
        if not match:
            raise Refusal("image archive config has no content identity")
        raw = read(name)
        digest = hashlib.sha256(raw).hexdigest()
        config = json.loads(raw)
        if digest != (match[1] or match[2]) or platform != config["os"] + "/" + config["architecture"]:
            raise Refusal("image archive config digest or platform differs")
        return "sha256:" + digest


def reduce_ancestry(rows):
    if not rows or rows[-1][0] != "/" or len(rows) > 64 or len({row[0] for row in rows}) != len(rows):
        raise Refusal("cgroup ancestry reader incomplete")
    expected = rows[0][0]
    values = [[], [], [], []]
    for path, memory, swap, cpu, pids in rows:
        if path != expected or not re.fullmatch(r"/(?:[A-Za-z0-9_.:-]+(?:/[A-Za-z0-9_.:-]+)*)?", path) or any(part in [".", ".."] for part in path.split("/")):
            raise Refusal("noncanonical or disconnected cgroup ancestry")
        expected = str(Path(path).parent)
        for index, raw in [(0, memory), (1, swap), (3, pids)]:
            if raw == "max":
                continue
            if not re.fullmatch(r"[0-9]+", raw) or (index != 1 and int(raw) <= 0):
                raise Refusal("invalid cgroup resource reader")
            values[index].append(Fraction(int(raw)))
        parts = cpu.split()
        if len(parts) != 2 or not parts[1].isdigit() or int(parts[1]) <= 0:
            raise Refusal("invalid CPU period reader")
        if parts[0] != "max":
            if not parts[0].isdigit() or int(parts[0]) <= 0:
                raise Refusal("invalid CPU quota reader")
            values[2].append(Fraction(int(parts[0]) * 1000, int(parts[1])))
    if any(not entries for entries in values):
        raise Refusal("unbounded effective cgroup resource")
    result = [min(entries) for entries in values]
    if any(value.denominator != 1 for value in result):
        raise Refusal("nonintegral effective resource quantity")
    return tuple(int(value) for value in result)


def admit_node(data, identity):
    limits = data["HostConfig"]
    actual = (limits["Memory"], limits["MemorySwap"], limits["NanoCpus"], limits["PidsLimit"])
    if actual != (NODE_MEMORY, NODE_MEMORY, 2000000000, NODE_PIDS) or data["Image"] != identity or data["State"]["Running"]:
        raise Refusal("node configured limits/image/state differ BEFORE start")


def docker_proxy(arguments):
    """Kind's node is created, inspected and admitted before its first start."""
    real = os.environ["JITML_CLUSTER_REAL_DOCKER"]
    command = [real, "--context", "colima-" + PROFILE]
    work = Path(os.environ["JITML_CLUSTER_PROXY_WORK"])
    if arguments and arguments[0] in ["run", "create"]:
        names = [arguments[i + 1] for i, value in enumerate(arguments[:-1]) if value == "--name"]
        names += [value.split("=", 1)[1] for value in arguments if value.startswith("--name=")]
        if names != ["jitml-probe-control-plane"] or NODE_IMAGE not in arguments:
            raise Refusal("unexpected Kind container creation refuses before launch")
        args = [value for value in arguments[1:] if value not in ["--detach", "--detach=true", "-d"]]
        caps = ["--pull=never", "--memory=" + str(NODE_MEMORY), "--memory-swap=" + str(NODE_MEMORY), "--cpus=2", "--pids-limit=" + str(NODE_PIDS)]
        identity = subprocess.check_output(command + ["create", *caps, *args], text=True, timeout=120).strip()
        data = json.loads(subprocess.check_output(command + ["inspect", identity], text=True, timeout=20))[0]
        (work / "node-prestart.json").write_text(json.dumps(data, sort_keys=True) + "\n")
        admit_node(data, os.environ["JITML_CLUSTER_NODE_IMAGE"])
        if arguments[0] == "run":
            subprocess.check_call(command + ["start", identity], stdout=subprocess.DEVNULL, timeout=60)
        print(identity)
        return 0
    os.execv(real, command + arguments)


class ClusterProbe(lifecycle.Probe):
    def __init__(self, root, receipt):
        super().__init__(root, receipt, False)
        self.producer = producer_identity(root)
        self.deadline = time.monotonic() + 1200
        self.cluster_created = False
        self.helpers_deleted = False
        self.cluster_deleted = False
        self.node = "jitml-probe-control-plane"
        self.real_docker = shutil.which("docker")
        self.kubeconfig = self.work / "kubeconfig"
        self.control_count = 0
        self.cluster_runtime_ready = False
        self.next_guest_observation = 0
        self.result_fields = []

    def reserve_read(self, observed, name, arguments, timeout=10):
        entry = {"command": arguments, "exit": None, "stdout": None, "stderr": None}
        observed.setdefault("inputs", {})[name] = entry
        try:
            result = subprocess.run(arguments, text=True, capture_output=True, timeout=timeout)
        except subprocess.TimeoutExpired as error:
            def stream(value):
                return value.decode("utf-8", errors="backslashreplace") if isinstance(value, bytes) else value
            entry.update(stdout=stream(error.stdout), stderr=stream(error.stderr), timeout=True)
            raise
        except Exception as error:
            entry["error"] = repr(error)
            raise
        entry.update(exit=result.returncode, stdout=result.stdout, stderr=result.stderr)
        if result.returncode:
            raise RuntimeError(name + " reader failed")
        return result.stdout

    def host_observation(self, admission=False):
        super().host_observation(admission=False)
        if self.cluster_runtime_ready and time.monotonic() >= self.next_guest_observation:
            self.observe_guest_reserves()
        if not admission:
            return
        observed = {"time": time.time(), "step": "cluster-admission", "reader": "complete"}
        try:
            # A fresh 8-GiB VM, two explicit disks and bounded image archives
            # must fit in addition to the protected already-running VM.
            total = int(self.reserve_read(observed, "physical-memory", ["sysctl", "-n", "hw.memsize"]))
            pressure = self.reserve_read(observed, "pressure", ["memory_pressure"])
            free = int(re.search(r"System-wide memory free percentage:\s*(\d+)%", pressure)[1])
            if total <= 0 or not 0 <= free <= 100:
                raise ValueError("malformed cluster admission observation")
            observed.update(free_percent=free, new_memory_bytes=8 * GIB, new_disk_bytes=55 * GIB,
                            host_free_bytes=shutil.disk_usage(self.root / ".build").free)
            if free < 20 + 800 * GIB / total or observed["host_free_bytes"] < 155 * GIB:
                observed["result"] = "reserve-failed"
                raise Refusal("new cluster VM does not fit host reserves")
            observed["result"] = "passed"
        except Refusal:
            self.failed_observation = observed
            raise
        except Exception as error:
            observed.update(reader="incomplete", result="reader-incomplete", error=repr(error))
            self.failed_observation = observed
            raise Refusal("cluster admission reader incomplete") from error
        finally:
            self.observations.write(json.dumps(observed, sort_keys=True) + "\n")

    def observe_guest_reserves(self):
        observed = {"time": time.time(), "step": self.step, "reader": "complete", "profile": PROFILE}
        try:
            raw = self.reserve_read(observed, "guest-reserves", ["colima", "--profile", PROFILE, "ssh", "--", "sh", "-c",
                "set -eu; awk '/MemAvailable:/{print $2}' /proc/meminfo; df -Pk /var/lib/docker"], timeout=15)
            lines = raw.splitlines()
            if len(lines) < 3 or not lines[0].isdigit() or len(lines[-1].split()) < 6 or not lines[-1].split()[3].isdigit():
                raise ValueError("malformed cluster VM reserve observation")
            available = int(lines[0]) * 1024
            disk = int(lines[-1].split()[3]) * 1024
            observed.update(available_memory_bytes=available, free_disk_bytes=disk)
            if available < GIB or disk < 5 * GIB:
                observed["result"] = "reserve-failed"
                raise Refusal("actual cluster VM reserve failed")
            observed["result"] = "passed"
            self.next_guest_observation = time.monotonic() + 10
        except Refusal:
            self.failed_observation = observed
            raise
        except Exception as error:
            observed.update(reader="incomplete", result="reader-incomplete", error=repr(error))
            self.failed_observation = observed
            raise Refusal("cluster VM reserve reader incomplete") from error
        finally:
            self.observations.write(json.dumps(observed, sort_keys=True) + "\n")

    def guest_budget(self, profile, exact=False):
        if not exact:
            return super().guest_budget(profile)
        raw = self.command(["colima", "--profile", profile, "ssh", "--", "sh", "-c",
                            "getconf _NPROCESSORS_ONLN; awk '/MemTotal:|MemAvailable:/{print $1,$2}' /proc/meminfo; df -Pk /; df -Pk /var/lib/docker"])
        (self.work / "probe-budget.txt").write_text(raw + "\n")
        lines = raw.splitlines()
        cpus = int(lines[0])
        memory = int(next(line.split()[1] for line in lines if line.startswith("MemTotal:"))) * 1024
        available = int(next(line.split()[1] for line in lines if line.startswith("MemAvailable:"))) * 1024
        root_disk, data_disk = int(lines[-3].split()[1]) * 1024, int(lines[-1].split()[1]) * 1024
        if cpus != 4 or not 7 * GIB <= memory <= 8.25 * GIB or available < 4 * GIB or not 15 * GIB <= root_disk <= 21 * GIB or not 25 * GIB <= data_disk <= 31 * GIB or int(lines[-1].split()[3]) * 1024 < 10 * GIB:
            raise Refusal("actual cluster VM CPU/RAM/disks do not fit the explicit budget")
        return cpus, memory, root_disk, data_disk

    def docker(self, *args, **kwargs):
        return self.command([self.real_docker, "--context", self.context, *args], **kwargs)

    def kubectl(self, *args, **kwargs):
        return self.command(["kubectl", "--kubeconfig", str(self.kubeconfig), "--context", "kind-jitml-probe", "--request-timeout=10s", *args], **kwargs)

    def require_fresh_profile(self):
        if not profile_is_absent(self.profiles()):
            raise Refusal("owned probe profile already exists; refusing to touch it")
        home = Path(os.environ.get("COLIMA_HOME", str(Path.home() / ".colima")))
        paths = [home / PROFILE, home / "_lima" / ("colima-" + PROFILE),
                 home / "_lima" / "_disks" / ("colima-" + PROFILE)]
        observed = [{"path": str(path), "present": path.exists() or path.is_symlink()} for path in paths]
        (self.work / "fresh-profile.json").write_text(json.dumps(observed, sort_keys=True) + "\n")
        if any(item["present"] for item in observed):
            raise Refusal("owned offline VM state exists; refusing to reuse or delete retained data")

    def require_empty_runtime(self):
        # Retain the VM until actual readers prove it contains no old state.
        self.data_written = True
        observed = {"reader": "incomplete", "inventory": {}}
        try:
            for name, args in [("containers", ("ps", "-aq")), ("volumes", ("volume", "ls", "-q")), ("images", ("image", "ls", "-q"))]:
                observed["inventory"][name] = self.docker(*args)
            observed["reader"] = "complete"
            if any(observed["inventory"].values()):
                observed["result"] = "retained-state"
                raise Refusal("unexpected old Docker state retained; refusing reuse or deletion")
            self.data_written = False
            observed["result"] = "passed"
        except Exception as error:
            observed["error"] = repr(error)
            raise
        finally:
            (self.work / "fresh-runtime.json").write_text(json.dumps(observed, sort_keys=True) + "\n")

    def run_controls(self):
        self.helper_only = True
        try:
            super().prepare_image()
            self.control_image = self.image
            output = self.helper("python3 -IB /probe/bootstrap/test-vm-cluster-probe.py", "-v", str(self.root / "bootstrap") + ":/probe/bootstrap:ro")
            if output != "cluster-controls-ok 17":
                raise Refusal("owned controls did not complete in the Linux helper")
            self.controls_passed = True
            self.control_count = 17
        finally:
            self.helper_only = False

    def prepare_images(self):
        self.context = "colima-jitml"
        self.images = {}
        architecture = self.docker("info", "--format", "{{.Architecture}}")
        platforms = {"aarch64": "linux/arm64", "arm64": "linux/arm64", "x86_64": "linux/amd64", "amd64": "linux/amd64"}
        if architecture not in platforms:
            raise Refusal("unsupported observed Docker platform: " + architecture)
        self.platform = platforms[architecture]
        for reference, allocation, packed, name in [(NODE_IMAGE, 3 * GIB, 4 * GIB, "node"), (BUSYBOX, 64 * 1024 ** 2, 128 * 1024 ** 2, "busybox")]:
            self.docker("pull", reference, timeout=180)
            observed = json.loads(self.docker("image", "inspect", reference))[0]
            if not re.fullmatch(r"sha256:[0-9a-f]{64}", observed["Id"]) or not 0 < observed["Size"] <= allocation:
                raise Refusal("image exceeds its unpacked allocation")
            archive = self.work / (name + ".tar")
            self.docker("image", "save", "--output", str(archive), reference, timeout=180)
            if not 0 < archive.stat().st_size <= packed or json.loads(self.docker("image", "inspect", reference))[0]["Id"] != observed["Id"]:
                raise Refusal("image archive allocation or stable identity differs")
            self.images[reference] = (observed["Id"], archive)
        self.pod_image_id = archive_config_identity(self.images[BUSYBOX][1], BUSYBOX, self.platform)
        (self.work / "pod-image.json").write_text(json.dumps({"platform": self.platform, "docker_image": self.images[BUSYBOX][0], "config_image": self.pod_image_id}, sort_keys=True) + "\n")

    def load_pod_image(self):
        destination = "/var/lib/containerd/jitml-probe-image.tar"
        self.docker("cp", str(self.images[BUSYBOX][1]), self.node + ":" + destination)
        self.docker("exec", "--privileged", self.node, "ctr", "--namespace=k8s.io", "images", "import", "--platform", self.platform,
                    "--digests", "--snapshotter=overlayfs", destination, timeout=180)
        self.docker("exec", self.node, "rm", "--", destination)

    def limits(self, pid=None):
        # Read each ancestor twice, in the actual node namespace. No inner
        # literal is treated as an inherited no-swap or PID observation.
        script = '''set -eu
member=/
if [ "$1" != node ]; then
 member=$(cat /proc/"$1"/cgroup)
 case "$member" in 0::/*) member=${member#0::} ;; *) exit 31 ;; esac
fi
case "$member" in *..*|*[!a-zA-Z0-9_./:-]*) exit 32 ;; esac
path=$member; n=0
while :; do
 n=$((n+1)); [ "$n" -le 64 ]
 printf '%s\\n' "$path"
 for field in memory.max memory.swap.max cpu.max pids.max; do cat "/sys/fs/cgroup${path%/}/$field"; done
 [ "$path" != / ] || break
 path=${path%/*}; [ -n "$path" ] || path=/
done
if [ "$1" != node ]; then [ "$(cat /proc/"$1"/cgroup)" = "0::$member" ]; fi
'''
        def read():
            output = self.docker("exec", self.node, "sh", "-c", script, "sh", str(pid) if pid else "node")
            lines = output.splitlines()
            if len(lines) % 5:
                raise Refusal("incomplete cgroup reader")
            return [tuple(lines[i:i + 5]) for i in range(0, len(lines), 5)]
        before, after = read(), read()
        if before != after:
            raise Refusal("cgroup membership or controls changed during observation")
        effective = reduce_ancestry(before)
        (self.work / ("cgroup-" + str(pid or "node") + ".json")).write_text(json.dumps({"rows": before, "effective": effective}, sort_keys=True) + "\n")
        return effective

    def pod_limits(self, pod):
        data = json.loads(self.kubectl("get", "pod", pod, "-o", "json"))
        if not any(item["type"] == "Ready" and item["status"] == "True" for item in data["status"]["conditions"]):
            raise Refusal("client/helper no longer ready together")
        status = data["status"]["containerStatuses"][0]
        identity = status["containerID"]
        if not re.fullmatch(r"containerd://[0-9a-f]{64}", identity):
            raise Refusal("pod runtime container identity is missing")
        runtime = json.loads(self.docker("exec", self.node, "crictl", "inspect", identity.removeprefix("containerd://")))
        pid = runtime["info"]["pid"]
        if not isinstance(pid, int) or pid <= 0:
            raise Refusal("pod process reader incomplete")
        actual = self.limits(pid)
        if actual != (64 * 1024 ** 2, 0, 100, 64):
            raise Refusal("effective pod ancestry does not match the admitted policy: " + repr(actual))
        return actual

    def oom_counter(self):
        raw = self.docker("exec", self.node, "cat", "/sys/fs/cgroup/memory.events")
        pairs = dict(line.split() for line in raw.splitlines())
        if not pairs.get("oom_kill", "").isdigit():
            raise Refusal("OOM counter reader incomplete")
        return int(pairs["oom_kill"])

    def allow_control_plane_scheduling(self):
        key = "node-role.kubernetes.io/control-plane"
        def tainted():
            node = json.loads(self.kubectl("get", "node", self.node, "-o", "json"))
            if not isinstance(node, dict) or not isinstance(node.get("spec"), dict):
                raise Refusal("node scheduling reader incomplete")
            taints = node["spec"].get("taints", [])
            if not isinstance(taints, list) or any(not isinstance(item, dict) or not isinstance(item.get("key"), str) or not isinstance(item.get("effect"), str) for item in taints):
                raise Refusal("node taint reader incomplete")
            return any(item["key"] == key for item in taints)
        # Single-node Kind versions may already allow workloads on the control
        # plane. Mutate only a taint actually observed, retaining real failures.
        if tainted():
            self.kubectl("taint", "node", self.node, key + "-")
            if tainted():
                raise Refusal("observed control-plane taint remains after removal")

    def run(self):
        for tool in ["colima", "docker", "kind", "kubectl"]:
            if not shutil.which(tool):
                raise Refusal("missing explicit operator dependency: " + tool)
        self.host_observation(admission=True)
        self.global_context = self.command([self.real_docker, "context", "show"])
        self.verify_context("colima-jitml", "jitml")
        self.require_fresh_profile()
        self.context = "colima-jitml"
        if self.docker("ps", "-q"):
            raise Refusal("protected cluster/workloads must be stopped")
        self.guest_budget("jitml")
        self.run_controls()
        self.prepare_images()
        self.host_observation(admission=True)
        self.require_fresh_profile()
        self.step = "start"
        self.created = True
        self.data_written = True
        self.command(["colima", "--profile", PROFILE, "start", "--cpus", "4", "--memory", "8", "--disk", "30", "--root-disk", "20", "--runtime", "docker", "--activate=false", "--kubernetes=false", "--mount-inotify=false"], timeout=180)
        self.context = "colima-" + PROFILE
        self.endpoint = self.verify_context(self.context, PROFILE)
        self.budget = self.guest_budget(PROFILE, exact=True)
        self.cluster_runtime_ready = True
        configuration = (Path(os.environ.get("COLIMA_HOME", str(Path.home() / ".colima"))) / PROFILE / "colima.yaml").read_text()
        if not all(re.search(pattern, configuration, re.M) for pattern in [r"^autoActivate:\s*false\s*$", r"^mountInotify:\s*false\s*$", r"^kubernetes:\s*\n(?:\s*#.*\n|\s*\n)*\s+enabled:\s*false\s*$"]):
            raise Refusal("actual automatic VM settings are not disabled")
        if self.command([self.real_docker, "context", "show"]) != self.global_context:
            raise Refusal("global context changed on VM start")
        if os.environ.get("JITML_CLUSTER_PROBE_FAIL_AFTER_START") == "1":
            self.step = "injected"
            raise Refusal("injected cluster failure after start")
        self.require_empty_runtime()
        self.step = "image-import"
        for reference, (identity, archive) in self.images.items():
            self.docker("load", "--input", str(archive), timeout=180)
            if json.loads(self.docker("image", "inspect", reference))[0]["Id"] != identity:
                raise Refusal("imported image identity differs")
        config = self.work / "kind.yaml"
        config.write_text('''kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
kubeadmConfigPatches:
- |
  kind: KubeletConfiguration
  podPidsLimit: 64
  systemReserved:
    cpu: 2500m
    memory: 6Gi
''')
        proxy = self.work / "bin"
        proxy.mkdir()
        wrapper = proxy / "docker"
        wrapper.write_text("#!/bin/sh\nexec " + shlex.join([sys.executable, str(self.root / "bootstrap/vm-cluster-probe.py"), "--docker-proxy"]) + ' "$@"\n')
        wrapper.chmod(0o700)
        environment = ["env", "PATH=" + str(proxy) + os.pathsep + os.environ["PATH"], "DOCKER_CONTEXT=" + self.context,
                       "KUBECONFIG=" + str(self.kubeconfig), "JITML_CLUSTER_REAL_DOCKER=" + self.real_docker,
                       "JITML_CLUSTER_PROXY_WORK=" + str(self.work), "JITML_CLUSTER_NODE_IMAGE=" + self.images[NODE_IMAGE][0]]
        self.cluster_created = True
        self.step = "kind-create"
        self.command(environment + ["kind", "create", "cluster", "--name", "jitml-probe", "--image", NODE_IMAGE, "--config", str(config), "--wait", "300s"], timeout=360)
        prestart = json.loads((self.work / "node-prestart.json").read_text())
        admit_node(prestart, self.images[NODE_IMAGE][0])
        kernel = self.limits()
        if kernel != (NODE_MEMORY, 0, 2000, NODE_PIDS):
            raise Refusal("actual node kernel limits differ")
        if os.environ.get("JITML_CLUSTER_PROBE_FAIL_AFTER_NODE") == "1":
            self.step = "injected-node"
            raise Refusal("injected cluster failure after admitted node start")
        self.allow_control_plane_scheduling()
        self.kubectl("wait", "--for=condition=Ready", "node", "--all", "--timeout=120s", timeout=130)
        node = json.loads(self.kubectl("get", "node", self.node, "-o", "json"))
        if not any(item["type"] == "Ready" and item["status"] == "True" for item in node["status"]["conditions"]):
            raise Refusal("node readiness changed before workload admission")
        allocated = node["status"]["allocatable"]
        if not 0 < quantity(allocated["memory"]) <= 2 * GIB or not 0 < quantity(allocated["cpu"]) <= Fraction(3, 2):
            raise Refusal("actual scheduler advertisement exceeds the hard node application budget")
        self.load_pod_image()
        cached = json.loads(self.docker("exec", self.node, "crictl", "images", "-o", "json"))
        if not any(image["id"] == self.pod_image_id for image in cached["images"]):
            raise Refusal("pod image does not match the explicitly prepared identity")
        before = self.oom_counter()
        self.step = "pods"
        pods = []
        for name, limit, command in [("client", "64Mi", ["sleep", "600"]), ("helper", "64Mi", ["sleep", "600"]), ("oom", "32Mi", ["sh", "-c", 'a=x; while true; do a="$a$a"; done'])]:
            pods.append({"apiVersion": "v1", "kind": "Pod", "metadata": {"name": name}, "spec": {"restartPolicy": "Never", "containers": [{"name": "c", "image": BUSYBOX, "imagePullPolicy": "Never", "command": command, "resources": {"requests": {"cpu": "10m", "memory": "16Mi"}, "limits": {"cpu": "100m", "memory": limit}}}]}})
        manifests = self.work / "pods.json"
        manifests.write_text(json.dumps({"apiVersion": "v1", "kind": "List", "items": pods}) + "\n")
        self.kubectl("apply", "-f", str(manifests))
        self.kubectl("wait", "--for=condition=Ready", "pod/client", "pod/helper", "--timeout=120s", timeout=130)
        client, helper = self.pod_limits("client"), self.pod_limits("helper")
        window = time.monotonic() + 60
        while time.monotonic() < window:
            self.host_observation()
            time.sleep(max(0, min(1, window - time.monotonic())))
        if self.pod_limits("client") != client or self.pod_limits("helper") != helper:
            raise Refusal("coexisting pod limits drifted during the window")
        oom = json.loads(self.kubectl("get", "pod", "oom", "-o", "json"))
        terminated = oom["status"]["containerStatuses"][0]["state"]["terminated"]
        after = self.oom_counter()
        if terminated["reason"] != "OOMKilled" or terminated["exitCode"] != 137 or after <= before:
            raise Refusal("real OOM refusal and counter increment were not observed")
        if self.limits() != kernel:
            raise Refusal("node kernel limits drifted during the window")
        cpu = self.docker("stats", "--no-stream", "--format", "{{.CPUPerc}}", self.node)
        self.result_fields = [("profile", PROFILE), ("started", self.started), ("node-image", self.images[NODE_IMAGE][0]),
            ("node-memory-cap-bytes", NODE_MEMORY), ("node-memory-swap-bytes", NODE_MEMORY), ("node-cpu-nano", 2000000000), ("node-pids", NODE_PIDS),
            ("node-ready", "true"), ("allocatable-memory", allocated["memory"]), ("allocatable-cpu", allocated["cpu"]),
            ("client-ready", "true"), ("helper-ready", "true"), ("oom-limit", "32Mi"), ("oom-reason", terminated["reason"]), ("oom-exit-code", terminated["exitCode"]),
            ("node-oom-kills-before", before), ("node-oom-kills-after", after), ("cpu-sample-percent", cpu), ("window-closed-by", "deadline"),
            ("node-prestart-verified", "true"), ("cgroup-ancestry-verified", "true"), ("allocatable-within-node-budget", "true"),
            ("controls-passed", str(self.controls_passed).lower()), ("control-count", self.control_count), ("control-image", self.control_image),
            ("preflight-helper-count", self.helper_count), ("preflight-helper-retired", str(self.current_helper is None).lower()), ("context-endpoint", self.endpoint), ("automatic-context-activation", "false"), ("embedded-kubernetes", "false"), ("mount-inotify", "false")]
        for prefix, values in [("node-kernel", kernel), ("client-effective", client), ("helper-effective", helper)]:
            self.result_fields += list(zip([prefix + "-memory-bytes", prefix + "-swap-bytes", prefix + "-cpu-milli", prefix + "-pids"], values))
        self.retire()
        self.write_receipt("jitml-vm-cluster-v2", self.result_fields + [("helpers-deleted", str(self.helpers_deleted).lower()), ("cluster-deleted", str(self.cluster_deleted).lower()),
            ("vm-stopped", "true"), ("vm-deleted", "true"), ("profile-absent-after", "true"), ("jitml-profile-running-after", "true"), ("context-unchanged", "true"),
            ("producer-sha256", self.producer), ("finished", int(time.time())), ("vm-cpus", self.budget[0]), ("vm-memory-bytes", self.budget[1]), ("vm-root-disk-bytes", self.budget[2]), ("vm-data-disk-bytes", self.budget[3])])

    def write_receipt(self, header, fields, path=None):
        if producer_identity(self.root) != self.producer:
            raise Refusal("cluster producer changed during observation")
        body = header + "\n" + "".join(key + " " + str(value) + "\n" for key, value in fields)
        destination = path or self.receipt
        temporary = destination.with_suffix(destination.suffix + ".tmp")
        temporary.write_text(body + "end " + hashlib.sha256(body.encode()).hexdigest() + "\n")
        temporary.replace(destination)

    def retire(self):
        if self.cleanup_deadline is None:
            self.cleanup_deadline = time.monotonic() + 240
        failures = []
        if self.cluster_created:
            try:
                self.kubectl("delete", "pods", "--all", "--ignore-not-found", "--grace-period=1", "--wait=true", "--timeout=30s", timeout=40, guarded=False)
                self.helpers_deleted = True
            except Exception as error:
                failures.append("pod retirement: " + repr(error))
            try:
                self.command(["env", "DOCKER_CONTEXT=" + self.context, "KUBECONFIG=" + str(self.kubeconfig), "kind", "delete", "cluster", "--name", "jitml-probe"], timeout=60, guarded=False)
                if self.docker("ps", "-aq", "--filter", "label=io.x-k8s.kind.cluster=jitml-probe", guarded=False):
                    raise Refusal("Kind node remains after deletion")
                self.cluster_created = False
                self.cluster_deleted = True
            except Exception as error:
                failures.append("Kind retirement: " + repr(error))
        try:
            super().retire()
        except Exception as error:
            failures.append("VM retirement: " + repr(error))
        observation = json.dumps({"failures": failures, "owned_profile_remaining": self.created, "cluster_remaining": self.cluster_created}, sort_keys=True) + "\n"
        (self.work / "cluster-retirement.json").write_text(observation)
        with (self.work / "cluster-retirement.jsonl").open("a") as history:
            history.write(observation)
        if failures:
            raise Refusal("; ".join(failures))


def main():
    if sys.argv[1:2] == ["--docker-proxy"]:
        return docker_proxy(sys.argv[2:])
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("receipt", nargs="?")
    args = parser.parse_args()
    root = Path(__file__).resolve().parent.parent
    receipt = Path(args.receipt or root / ".build/runtime/vm-lifecycle/cluster-receipt.txt").resolve()
    if not receipt.is_relative_to((root / ".build").resolve()):
        parser.error("raw cluster receipts belong under ignored .build/")
    probe = ClusterProbe(root, receipt)
    injected = any(os.environ.get(name) == "1" for name in ["JITML_CLUSTER_PROBE_FAIL_AFTER_START", "JITML_CLUSTER_PROBE_FAIL_AFTER_NODE"])
    if receipt.exists() and not injected:
        shutil.copy2(receipt, probe.work / "previous-receipt.txt")
        receipt.unlink()
    def cancel(_signal, _frame):
        raise Refusal("operator cancelled")
    signal.signal(signal.SIGINT, cancel)
    signal.signal(signal.SIGTERM, cancel)
    result = 0
    absent = False
    try:
        probe.run()
        absent = True
    except BaseException as error:
        result = 1
        cleanup = "complete"
        try:
            probe.retire()
        except Exception as failure:
            cleanup = repr(failure)
        try:
            absent = profile_is_absent(probe.profiles())
        except Exception as reader_error:
            absent = False
            cleanup += "; profile absence reader incomplete: " + repr(reader_error)
        probe.write_receipt("jitml-vm-cluster-failure-v2", [("profile", PROFILE), ("step", probe.step), ("error", str(error).replace("\n", " ")), ("cleanup", cleanup), ("profile-absent-after", str(absent).lower()), ("producer-sha256", probe.producer)], receipt.with_name("cluster-receipt.failure.txt"))
        print("cluster probe refused: " + str(error), file=sys.stderr)
    finally:
        (probe.work / "result.json").write_text(json.dumps({"exit": result, "failed_observation": probe.failed_observation, "owned_profile_retired": not probe.created, "profile_absent_after": absent}, sort_keys=True) + "\n")
        probe.observations.close()
    print("operator logs: " + str(probe.work))
    return result


if __name__ == "__main__":
    sys.exit(main())
