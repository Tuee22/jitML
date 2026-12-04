#!/usr/bin/env python3
"""Explicit, finite operator probe. Never called by a test or build command."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import shlex
import signal
import subprocess
import sys
import tarfile
import tempfile
import threading
import time

GIB = 1024 ** 3
MEMORY = 512 * 1024 ** 2
TMPFS = 64 * 1024 ** 2
PROFILE = "jitml-probe"
IMAGE = "busybox:1.37.0"

HELPER_CONTROLS = [
    "test_wrong_actual_limits_refuse_before_start",
    "test_success_verifies_before_start_and_retires",
    "test_existing_profile_refuses_without_start",
    "test_incomplete_reader_is_not_a_failed_reserve",
    "test_failed_sample_is_retained_with_its_actual_value",
    "test_producer_identity_changes_and_rejects_links",
    "test_missing_canonical_application_image_is_never_pulled_or_built",
    "test_cached_application_image_uses_immutable_observed_identity",
    "test_control_preflight_partitions_owners_and_restores_mode_on_failure",
]
PRESERVATION_CONTROLS = [
    "test_stop_failure_still_attempts_delete_and_keeps_failure",
    "test_unproved_original_data_stops_without_destructive_delete",
    "test_recovery_retains_and_verifies_exact_original_data",
    "test_changed_original_data_cannot_authorize_deletion",
    "test_unsafe_archive_identity_cannot_authorize_deletion",
    "test_missing_and_oversize_archives_cannot_authorize_deletion",
    "test_publication_is_read_back_and_actually_invalidated",
    "test_missing_and_changed_publication_refuse_invalidation_claim",
]


def producer_identity(root):
    digest = hashlib.sha256(b"jitml-vm-probe-code-v1\0")
    for name in ["vm-lifecycle-probe.sh", "vm-lifecycle-probe.py", "test-vm-lifecycle-probe.py"]:
        path = root / "bootstrap" / name
        if path.is_symlink() or not path.is_file():
            raise RuntimeError("invalid producer file: " + name)
        data = path.read_bytes().replace(b"\r\n", b"\n")
        digest.update(name.encode() + b"\0" + str(len(data)).encode() + b"\0" + data + b"\0")
    return digest.hexdigest()


class Refusal(Exception):
    pass


class Probe:
    def __init__(self, root, receipt, helper_only):
        self.root, self.receipt, self.helper_only = root, receipt, helper_only
        receipt.parent.mkdir(parents=True, exist_ok=True)
        self.work = Path(tempfile.mkdtemp(prefix="attempt.", dir=receipt.parent))
        self.deadline = time.monotonic() + 420
        self.cleanup_deadline = None
        self.started = int(time.time())
        self.producer = producer_identity(root)
        self.context = "colima-jitml" if helper_only else "colima-" + PROFILE
        self.created = False
        self.ready = False
        self.current_helper = None
        self.helper_count = 0
        self.controls_passed = False
        self.control_count = 0
        self.control_image = ""
        self.sequence = 0
        self.step = "readiness"
        self.observations = (self.work / "observations.jsonl").open("a", buffering=1)
        self.failed_observation = None
        self.global_context = None
        self.data_written = False
        self.recovery_verified = False
        self.restored_verified = False
        self.publication = None
        self.publication_invalidated = False

    def command(self, args, timeout=60, guarded=True):
        self.sequence += 1
        stem = self.work / ("command-%03d" % self.sequence)
        result = {"command": args, "step": self.step, "started": time.time()}
        outputs = [bytearray(), bytearray()]
        capture_errors = []
        limit = 4 * 1024 ** 2
        if not guarded and self.cleanup_deadline is not None and time.monotonic() >= self.cleanup_deadline:
            result.update(exit=None, finished=time.time(), cause="retirement deadline reached before launch")
            Path(str(stem) + ".json").write_text(json.dumps(result, sort_keys=True) + "\n")
            raise Refusal("finite retirement deadline reached")
        process = subprocess.Popen(args, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                   start_new_session=True)

        def capture(stream, index):
            try:
                with Path(str(stem) + (".stdout" if index == 0 else ".stderr")).open("wb") as target:
                    while True:
                        chunk = stream.read(16384)
                        if not chunk:
                            return
                        remaining = max(0, limit - len(outputs[index]))
                        kept = chunk[:remaining]
                        outputs[index].extend(kept)
                        target.write(kept)
                        if len(chunk) > remaining and "capture-limit" not in capture_errors:
                            capture_errors.append("capture-limit")
            except Exception as error:
                capture_errors.append("reader-incomplete: " + repr(error))

        readers = [threading.Thread(target=capture, args=(process.stdout, 0), daemon=True),
                   threading.Thread(target=capture, args=(process.stderr, 1), daemon=True)]
        for reader in readers:
            reader.start()
        cause = None
        end = time.monotonic() + timeout
        if not guarded and self.cleanup_deadline is not None:
            end = min(end, self.cleanup_deadline)
        try:
            while process.poll() is None:
                if capture_errors:
                    raise Refusal(capture_errors[0])
                if time.monotonic() > end or (guarded and time.monotonic() > self.deadline):
                    raise Refusal("finite command deadline reached")
                if guarded:
                    self.host_observation()
                time.sleep(0.5)
        except Exception as error:
            cause = str(error)
            # The unreaped, live group leader belongs to this Popen. Never signal
            # a group after its leader has been observed/reaped as exited.
            if process.poll() is None:
                try:
                    os.killpg(process.pid, signal.SIGTERM)
                except ProcessLookupError:
                    pass
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    if process.poll() is None:
                        try:
                            os.killpg(process.pid, signal.SIGKILL)
                        except ProcessLookupError:
                            pass
                    process.wait(timeout=5)
        finally:
            for reader in readers:
                reader.join(timeout=3)
            if any(reader.is_alive() for reader in readers):
                capture_errors.append("reader-incomplete: stream remained open")
            result.update(exit=process.returncode, finished=time.time(), cause=cause,
                          capture_errors=capture_errors)
            Path(str(stem) + ".json").write_text(json.dumps(result, sort_keys=True) + "\n")
        if cause or capture_errors or process.returncode:
            raise Refusal("command failed: " + json.dumps(result, sort_keys=True))
        return outputs[0].decode("utf-8", errors="strict").strip()

    def host_observation(self, admission=False):
        observed = {"time": time.time(), "step": self.step, "reader": "complete", "inputs": {}}
        def stream(value):
            return value.decode("utf-8", errors="backslashreplace") if isinstance(value, bytes) else value
        def read(name, arguments):
            entry = {"command": arguments, "exit": None, "stdout": None, "stderr": None}
            observed["inputs"][name] = entry
            try:
                result = subprocess.run(arguments, text=True, capture_output=True, timeout=10)
            except subprocess.TimeoutExpired as error:
                entry.update(stdout=stream(error.stdout), stderr=stream(error.stderr), timeout=True)
                raise
            except Exception as error:
                entry["error"] = repr(error)
                raise
            entry.update(exit=result.returncode, stdout=result.stdout, stderr=result.stderr)
            if result.returncode:
                raise RuntimeError(name + " reader failed")
            return result.stdout
        try:
            if sys.platform == "darwin":
                pressure = read("pressure", ["memory_pressure"])
                swap = read("swap", ["sysctl", "-n", "vm.swapusage"])
                total = int(read("physical-memory", ["sysctl", "-n", "hw.memsize"]))
                free = int(re.search(r"System-wide memory free percentage:\s*(\d+)%", pressure)[1])
                match = re.search(r"used =\s*([\d.]+)([MG])", swap)
                swap_mib = float(match[1]) * (1024 if match[2] == "G" else 1)
            else:
                observed["inputs"]["meminfo"] = {"path": "/proc/meminfo", "stdout": None}
                raw_meminfo = Path("/proc/meminfo").read_text()
                observed["inputs"]["meminfo"]["stdout"] = raw_meminfo
                values = dict(re.findall(r"^(\w+):\s+(\d+)", raw_meminfo, re.M))
                total = int(values["MemTotal"]) * 1024
                free = int(values["MemAvailable"]) * 100 // int(values["MemTotal"])
                swap_mib = (int(values["SwapTotal"]) - int(values["SwapFree"])) / 1024
            if total <= 0 or not 0 <= free <= 100 or swap_mib < 0:
                raise ValueError("malformed host resource observation")
            disk = shutil.disk_usage(self.root / ".build").free
            observed.update(free_percent=free, swap_mib=swap_mib, host_free_bytes=disk)
            # Reserve both explicit 20-GiB disks before provisioning; no old VM's
            # sizing is used as proof. Retain the 100-GiB host disk reserve.
            memory_reserve = 20 + (400 * GIB / total if admission and not self.helper_only else 0)
            disk_reserve = 100 * GIB + (40 * GIB if not self.helper_only else 0)
            if free < memory_reserve or swap_mib > 1024 or disk < disk_reserve:
                observed["result"] = "reserve-failed"
                raise Refusal("host reserve failed")
            observed["result"] = "passed"
        except Refusal:
            self.failed_observation = observed
            raise
        except Exception as error:
            observed.update(reader="incomplete", result="reader-incomplete", error=repr(error))
            self.failed_observation = observed
            raise Refusal("host reserve reader incomplete") from error
        finally:
            self.observations.write(json.dumps(observed, sort_keys=True) + "\n")

    def docker(self, *args, **kwargs):
        return self.command(["docker", "--context", self.context, *args], **kwargs)

    def profiles(self):
        return self.command(["colima", "list", "--json"], guarded=False)

    def verify_context(self, context, profile):
        value = json.loads(self.command(["docker", "context", "inspect", context]))[0]
        endpoint = value["Endpoints"]["docker"]["Host"]
        expected = Path(os.environ.get("COLIMA_HOME", str(Path.home() / ".colima"))) / profile / "docker.sock"
        if endpoint != "unix://" + str(expected) or not expected.is_socket():
            raise Refusal("context endpoint is not the owned profile: " + endpoint)
        return endpoint

    def guest_budget(self, profile, exact=False):
        raw = self.command(["colima", "--profile", profile, "ssh", "--", "sh", "-c",
                            "getconf _NPROCESSORS_ONLN; awk '/MemTotal:|MemAvailable:/{print $1,$2}' /proc/meminfo; df -Pk /; df -Pk /var/lib/docker"])
        (self.work / (profile + "-budget.txt")).write_text(raw + "\n")
        lines = raw.splitlines()
        cpus = int(lines[0])
        total = int(next(line.split()[1] for line in lines if line.startswith("MemTotal:"))) * 1024
        available = int(next(line.split()[1] for line in lines if line.startswith("MemAvailable:"))) * 1024
        disk = int(lines[-1].split()[3]) * 1024
        root_size = int(lines[-3].split()[1]) * 1024
        data_size = int(lines[-1].split()[1]) * 1024
        if exact and not all(15 * GIB <= size <= 21 * GIB for size in [root_size, data_size]):
            raise Refusal("actual VM disks differ from the explicit 20+20 GiB budget")
        if (exact and (cpus != 2 or not 3.5 * GIB <= total <= 4.25 * GIB)) or available < 2 * GIB or disk < 2 * GIB:
            raise Refusal("actual VM budget does not fit the helper and reserves: " + raw)
        return cpus, total, root_size, data_size

    def prepare_image(self):
        self.step = "image-cache"
        # Image preparation is explicit, before any throwaway VM lifecycle.
        # The application-image control uses the already cached canonical image;
        # it never builds or pulls a missing application image implicitly.
        reference = "jitml:local" if self.helper_only else IMAGE
        if not self.helper_only:
            self.docker("pull", reference, timeout=120)
        image = json.loads(self.docker("image", "inspect", reference))[0]
        identity = image["Id"]
        allocation = 64 * GIB if self.helper_only else 64 * 1024 ** 2
        if not re.fullmatch(r"sha256:[0-9a-f]{64}", identity) or not 0 < image["Size"] <= allocation:
            raise Refusal("helper image identity or unpacked allocation is invalid")
        self.image = identity
        if not self.helper_only:
            self.image_archive = self.work / "helper-image.tar"
            self.docker("image", "save", "--output", str(self.image_archive), identity)
            if not 0 < self.image_archive.stat().st_size <= 128 * 1024 ** 2:
                raise Refusal("packed helper image exceeds its host-backed allocation")

    def run_controls(self):
        original_mode = self.helper_only
        names = HELPER_CONTROLS if original_mode else PRESERVATION_CONTROLS
        self.controls_passed = False
        self.control_count = 0
        # Hermetic controls run in the Linux project image, not on the host.
        # A read-only mount supplies the exact current producer and control code.
        self.helper_only = True
        try:
            self.prepare_image()
            self.control_image = self.image
            self.step = "helper-controls" if original_mode else "preservation-controls"
            command = shlex.join(["python3", "-IB", "/probe/bootstrap/test-vm-lifecycle-probe.py",
                                  *["ProbeControls." + name for name in names]])
            self.helper(command, "-v", str(self.root / "bootstrap") + ":/probe/bootstrap:ro")
        finally:
            self.helper_only = original_mode
        self.control_count = len(names)
        self.controls_passed = True

    def verify_recovery(self, original):
        path = self.work / "recovery.tar"
        if path.is_symlink() or not path.is_file() or not 0 < path.stat().st_size <= 1048576:
            raise Refusal("recovery archive is missing, unsafe or over allocation")
        try:
            with tarfile.open(path, "r:") as archive:
                entries = archive.getmembers()
                files = [entry for entry in entries if entry.isfile()]
                if len(entries) > 2 or len(files) != 1 or files[0].name not in ["original.txt", "./original.txt"]:
                    raise Refusal("recovery archive has unexpected original-data identities")
                if any(not (entry.isdir() and entry.name in [".", "./"] or entry is files[0]) for entry in entries):
                    raise Refusal("recovery archive contains an unsafe member")
                if not 0 < files[0].size <= 131072:
                    raise Refusal("original recovery data exceeds allocation")
                payload = archive.extractfile(files[0]).read(131073)
            expected = "".join(str(value) + "\n" for value in range(1, 5001)).encode()
            if payload != expected or hashlib.sha256(payload).hexdigest() != original:
                raise Refusal("original recovery data does not match the retained before-state")
            with path.open("rb") as retained:
                os.fsync(retained.fileno())
        except (OSError, tarfile.TarError) as error:
            raise Refusal("recovery archive reader incomplete: " + repr(error)) from error
        (self.work / "recovery.json").write_text(json.dumps({"original_sha256": original,
            "archive_sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
            "generation": 1, "bytes": path.stat().st_size}, sort_keys=True) + "\n")
        self.recovery_verified = True

    def publish(self, original):
        if not self.recovery_verified:
            raise Refusal("publication requires verified original recovery data")
        self.publication = self.work / "publication.json"
        self.publication_bytes = (json.dumps({"profile": PROFILE, "context": self.endpoint,
            "generation": 1, "original_sha256": original, "ready": self.ready}, sort_keys=True) + "\n").encode()
        self.publication.write_bytes(self.publication_bytes)
        if self.publication.read_bytes() != self.publication_bytes:
            raise Refusal("publication readback differs")

    def invalidate_publication(self):
        if not self.publication or not self.publication.is_file():
            raise Refusal("original lifecycle publication is missing")
        observed = self.publication.read_bytes()
        if observed != self.publication_bytes:
            raise Refusal("original lifecycle publication changed")
        (self.work / "publication.invalidated.json").write_bytes(observed)
        self.publication.unlink()
        if self.publication.exists():
            raise Refusal("lifecycle publication remains after invalidation")
        self.publication_invalidated = True

    def helper(self, script, *mounts, recovery_digest=None):
        self.guest_budget("jitml" if self.helper_only else PROFILE, exact=not self.helper_only)
        name = "jitml-probe-helper-" + self.work.name.removeprefix("attempt.") + "-" + str(self.helper_count)
        self.current_helper = self.docker("create", "--name", name, "--pull=never", "--cpus=0.5",
            "--memory=" + str(MEMORY), "--memory-swap=" + str(MEMORY), "--pids-limit=64", "--network=none",
            "--tmpfs", "/tmp:rw,nosuid,nodev,size=" + str(TMPFS), *mounts,
            "--entrypoint", "sh", self.image, "-c", '''set -eu
[ "$(cat /sys/fs/cgroup/memory.max)" = 536870912 ]
[ "$(cat /sys/fs/cgroup/memory.swap.max)" = 0 ]
[ "$(cat /sys/fs/cgroup/pids.max)" = 64 ]
awk '$1 != "max" && $1 * 2 == $2 {good=1} END {exit !good}' /sys/fs/cgroup/cpu.max
exec sh -c "$1"
''', "sh", script)
        data = json.loads(self.docker("inspect", self.current_helper))[0]
        limits = data["HostConfig"]
        actual = (limits["NanoCpus"], limits["Memory"], limits["MemorySwap"], limits["PidsLimit"], limits["Tmpfs"].get("/tmp"))
        expected = (500000000, MEMORY, MEMORY, 64, "rw,nosuid,nodev,size=" + str(TMPFS))
        if actual != expected or data["Image"] != self.image:
            raise Refusal("actual configured helper limits/image differ before start: " + repr(actual))
        (self.work / (name + ".json")).write_text(json.dumps(data, sort_keys=True) + "\n")
        output = self.docker("start", "--attach", self.current_helper)
        state = json.loads(self.docker("inspect", self.current_helper))[0]["State"]
        if state["ExitCode"] != 0 or state["OOMKilled"]:
            raise Refusal("helper did not complete: " + repr(state))
        if recovery_digest is not None:
            self.docker("cp", self.current_helper + ":/snap/gen1.tar", str(self.work / "recovery.tar"))
            self.verify_recovery(recovery_digest)
        self.docker("rm", self.current_helper)
        self.current_helper = None
        self.helper_count += 1
        return output

    def write_receipt(self, header, fields, path=None):
        if producer_identity(self.root) != self.producer:
            raise Refusal("producer source changed during probe")
        body = header + "\n" + "".join(key + " " + str(value) + "\n" for key, value in fields)
        data = body + "end " + hashlib.sha256(body.encode()).hexdigest() + "\n"
        destination = path or self.receipt
        temporary = destination.with_suffix(destination.suffix + ".tmp")
        temporary.write_text(data)
        temporary.replace(destination)

    def helper_fields(self):
        return [("producer-sha256", self.producer), ("helper-image", self.image),
                ("control-image", self.control_image), ("control-count", self.control_count),
                ("controls-passed", str(self.controls_passed).lower()),
                ("helper-cpu-nano", 500000000), ("helper-memory-bytes", MEMORY),
                ("helper-memory-swap-bytes", MEMORY), ("helper-pids", 64),
                ("helper-tmpfs-bytes", TMPFS), ("helper-prestart-verified", "true"),
                ("helper-kernel-verified", "true"), ("helper-count", self.helper_count),
                ("helper-retired", str(self.current_helper is None).lower())]

    def run(self):
        for tool in ["colima", "docker"]:
            if not shutil.which(tool):
                raise Refusal("missing operator dependency: " + tool)
        self.host_observation(admission=True)
        self.global_context = self.command(["docker", "context", "show"])
        self.verify_context("colima-jitml", "jitml")
        if self.command(["docker", "--context", "colima-jitml", "ps", "-q"]):
            raise Refusal("protected jitml workload/cluster must be stopped before probe")
        if not self.helper_only:
            # list --json is JSON-lines, and each entry has a name field.
            entries = [json.loads(line) for line in self.profiles().splitlines() if line.strip()]
            if any(entry.get("name") == PROFILE for entry in entries):
                raise Refusal("probe profile already exists; refusing to touch it")
        self.context = "colima-jitml"
        self.guest_budget("jitml")
        self.run_controls()
        if not self.helper_only:
            self.prepare_image()
        if not self.helper_only:
            self.step = "start"
            self.created = True
            self.command(["colima", "--profile", PROFILE, "start", "--cpus", "2", "--memory", "4",
                          "--disk", "20", "--root-disk", "20", "--runtime", "docker",
                          "--activate=false", "--kubernetes=false", "--mount-inotify=false"], timeout=180)
            self.context = "colima-" + PROFILE
            self.endpoint = self.verify_context(self.context, PROFILE)
            self.cpus, self.memory, self.root_disk, self.data_disk = self.guest_budget(PROFILE, exact=True)
            config = Path(os.environ.get("COLIMA_HOME", str(Path.home() / ".colima"))) / PROFILE / "colima.yaml"
            configuration = config.read_text()
            section = None
            kubernetes_disabled = False
            for line in configuration.splitlines():
                content = line.split("#", 1)[0].rstrip()
                if not content.strip():
                    continue
                if not content.startswith((" ", "\t")):
                    section = content.removesuffix(":")
                elif section == "kubernetes" and content.strip() == "enabled: false":
                    kubernetes_disabled = True
            if not kubernetes_disabled:
                raise Refusal("actual VM configuration enables embedded Kubernetes")
            if not re.search(r"^autoActivate:\s*false\s*$", configuration, re.M) or not re.search(r"^mountInotify:\s*false\s*$", configuration, re.M):
                raise Refusal("actual VM configuration enables context activation or mount inotify")
            self.ready = self.docker("info", "--format", "{{.ServerVersion}}")
            if not self.ready or self.command(["docker", "context", "show"]) != self.global_context:
                raise Refusal("VM readiness/context activation mismatch")
            if os.environ.get("JITML_VM_PROBE_FAIL_AFTER_START") == "1":
                self.step = "injected"
                raise Refusal("injected failure after start")
        if not self.helper_only:
            self.docker("image", "load", "--input", str(self.image_archive))
            loaded = json.loads(self.docker("image", "inspect", self.image))[0]
            if loaded["Id"] != self.image or not 0 < loaded["Size"] <= 64 * 1024 ** 2:
                raise Refusal("probe cache differs from the explicitly prepared immutable helper image")
        self.step = "helper-control" if self.helper_only else "data"
        if self.helper_only:
            self.helper("printf 'bounded-helper-ok\\n'")
            self.retire()
            self.write_receipt("jitml-vm-helper-v1", self.helper_fields())
            return
        self.data_written = True
        before = self.helper("seq 1 5000 > /data/original.txt; sync; sha256sum /data/original.txt", "-v", "origvol:/data").split()[0]
        self.helper("tar cf /snap/gen1.tar -C /data .; sync; test $(stat -c %s /snap/gen1.tar) -le 1048576", "-v", "origvol:/data", "-v", "snapvol:/snap", recovery_digest=before)
        if not self.recovery_verified:
            raise Refusal("unproved preservation prevents original-volume deletion")
        self.publish(before)
        self.docker("volume", "rm", "origvol")
        self.helper("tar xf /snap/gen1.tar -C /data; sync", "-v", "origvol:/data", "-v", "snapvol:/snap")
        after = self.helper("sha256sum /data/original.txt", "-v", "origvol:/data").split()[0]
        if not re.fullmatch(r"[0-9a-f]{64}", before) or before != after:
            raise Refusal("original data did not restore exactly")
        self.restored_verified = True
        self.step = "retire"
        self.invalidate_publication()
        self.retire()
        if int(time.time()) - self.started >= 600:
            raise Refusal("complete lifecycle exceeded its finite 600-second window")
        self.write_receipt("jitml-vm-lifecycle-v2", [("profile", PROFILE), ("started", self.started),
            ("vm-ready", self.ready), ("original-sha256", before), ("restored-sha256", after),
            ("snapshot-generation", 1), ("publication-invalidated", str(self.publication_invalidated).lower()),
            ("vm-stopped", "true"), ("vm-deleted", "true"), ("profile-absent-after", "true"),
            ("jitml-profile-running-after", "true"), ("finished", int(time.time())),
            ("vm-cpus", self.cpus), ("vm-memory-bytes", self.memory),
            ("vm-root-disk-bytes", self.root_disk), ("vm-data-disk-bytes", self.data_disk),
            ("context-endpoint", self.endpoint), ("automatic-context-activation", "false"), ("embedded-kubernetes", "false"), ("mount-inotify", "false"),
            ("vm-stop-exit", 0), ("vm-delete-exit", 0)] + self.helper_fields())

    def retire(self):
        if self.cleanup_deadline is None:
            self.cleanup_deadline = time.monotonic() + 180
        failures = []
        if self.publication and not self.publication_invalidated:
            try:
                self.invalidate_publication()
            except Exception as error:
                failures.append("publication invalidation: " + repr(error))
        if self.current_helper:
            try:
                self.docker("rm", "--force", self.current_helper, guarded=False)
                self.current_helper = None
            except Exception as error:
                failures.append("helper retirement: " + repr(error))
        if self.created:
            safe_to_delete = not self.data_written or (self.recovery_verified and self.restored_verified)
            operations = [("stop", [], 60)]
            if safe_to_delete:
                operations.append(("delete", ["--force", "--data"], 90))
            else:
                failures.append("unproved original data retained in stopped probe profile")
            for operation, options, timeout in operations:
                try:
                    self.command(["colima", "--profile", PROFILE, operation, *options], timeout=timeout, guarded=False)
                except Exception as error:
                    failures.append(operation + ": " + repr(error))
            try:
                entries = [json.loads(line) for line in self.profiles().splitlines() if line.strip()]
                self.created = any(entry.get("name") == PROFILE for entry in entries)
                if self.created:
                    failures.append("probe profile not retired")
                else:
                    self.current_helper = None
            except Exception as error:
                failures.append("retirement reader incomplete: " + repr(error))
        if self.global_context:
            try:
                if self.command(["docker", "context", "show"], guarded=False) != self.global_context:
                    failures.append("global Docker context changed")
                self.command(["docker", "--context", "colima-jitml", "info", "--format", "{{.ID}}"], guarded=False)
            except Exception as error:
                failures.append("protected profile observation: " + repr(error))
        (self.work / "retirement.json").write_text(json.dumps({"failures": failures, "owned_profile_still_present": self.created}, sort_keys=True) + "\n")
        if failures:
            raise Refusal("; ".join(failures))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--helper-only", action="store_true")
    parser.add_argument("receipt", nargs="?")
    args = parser.parse_args()
    root = Path(__file__).resolve().parent.parent
    default = "helper-receipt.txt" if args.helper_only else "receipt.txt"
    receipt = Path(args.receipt or root / ".build/runtime/vm-lifecycle" / default).resolve()
    if not receipt.is_relative_to((root / ".build").resolve()):
        parser.error("raw probe receipts belong under ignored .build/")
    probe = Probe(root, receipt, args.helper_only)
    result = 0
    def cancel(_signal, _frame):
        raise Refusal("operator cancelled")
    signal.signal(signal.SIGTERM, cancel)
    signal.signal(signal.SIGINT, cancel)
    injected = not args.helper_only and os.environ.get("JITML_VM_PROBE_FAIL_AFTER_START") == "1"
    if receipt.exists() and not injected:
        shutil.copy2(receipt, probe.work / "previous-receipt.txt")
        receipt.unlink()
    try:
        probe.run()
    except BaseException as error:
        result = 1
        cleanup = "complete"
        try:
            probe.retire()
        except Exception as stop_error:
            cleanup = repr(stop_error)
        try:
            absent = not any(json.loads(line).get("name") == PROFILE for line in probe.profiles().splitlines() if line.strip())
        except Exception as observation_error:
            absent = False
            cleanup += "; retirement reader incomplete: " + repr(observation_error)
        fields = [("profile", PROFILE), ("step", probe.step), ("exit", 1),
                  ("error", str(error).replace("\n", " ")), ("profile-absent-after", str(absent).lower()),
                  ("cleanup", cleanup), ("producer-sha256", probe.producer)]
        try:
            probe.write_receipt("jitml-vm-lifecycle-failure-v2", fields,
                                receipt.with_name(receipt.stem + ".failure.txt"))
        except Exception as receipt_error:
            (probe.work / "receipt-incomplete.txt").write_text(repr(receipt_error) + "\n" + repr(fields) + "\n")
        print("probe refused: " + str(error), file=sys.stderr)
    finally:
        probe.observations.close()
        (probe.work / "result.json").write_text(json.dumps({"exit": result, "failed_observation": probe.failed_observation,
                                                           "profile_retired": not probe.created}, sort_keys=True) + "\n")
    print("operator logs: " + str(probe.work))
    return result


if __name__ == "__main__":
    sys.exit(main())
