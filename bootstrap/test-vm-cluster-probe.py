#!/usr/bin/env python3
"""Owned hermetic controls; executed in the bounded Linux project helper."""
import importlib.util
import hashlib
import io
import json
import os
from pathlib import Path
import subprocess
import tarfile
import tempfile
import unittest
from unittest.mock import Mock, patch

spec = importlib.util.spec_from_file_location("cluster", Path(__file__).with_name("vm-cluster-probe.py"))
cluster = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cluster)


def rows():
    return [("/pod/container", "67108864", "max", "10000 100000", "max"),
            ("/pod", "max", "max", "max 100000", "64"),
            ("/", str(cluster.NODE_MEMORY), "0", "200000 100000", "2048")]


def node():
    return {"HostConfig": {"Memory": cluster.NODE_MEMORY, "MemorySwap": cluster.NODE_MEMORY,
                           "NanoCpus": 2000000000, "PidsLimit": 2048}, "Image": "sha256:" + "a" * 64,
            "State": {"Running": False}}


class ClusterControls(unittest.TestCase):
    def test_actual_ancestry_reduces_unlimited_inner_swap_and_pids(self):
        self.assertEqual(cluster.reduce_ancestry(rows()), (67108864, 0, 100, 64))

    def test_missing_parent_reader_refuses(self):
        for invalid in [[], rows()[:-1], [rows()[0], rows()[-1]]]:
            with self.assertRaises(cluster.Refusal):
                cluster.reduce_ancestry(invalid)

    def test_traversal_and_duplicate_ancestors_refuse(self):
        for path in ["/pod/../container", "relative", "/pod//container", "/pod/./container"]:
            invalid = rows()
            invalid[0] = (path, *invalid[0][1:])
            with self.assertRaises(cluster.Refusal):
                cluster.reduce_ancestry(invalid)

    def test_invalid_and_unbounded_controls_refuse(self):
        for field, value in [(1, "-1"), (2, "bad"), (3, "0 100000"), (3, "10000 0"), (4, "0")]:
            invalid = rows()
            changed = list(invalid[0]); changed[field] = value; invalid[0] = tuple(changed)
            with self.assertRaises(cluster.Refusal):
                cluster.reduce_ancestry(invalid)
        invalid = [tuple("max" if index == 2 else value for index, value in enumerate(row)) for row in rows()]
        with self.assertRaises(cluster.Refusal):
            cluster.reduce_ancestry(invalid)

    def test_fractional_cpu_is_not_rounded_to_policy(self):
        invalid = rows()
        invalid[0] = (*invalid[0][:3], "1 3000", invalid[0][4])
        with self.assertRaises(cluster.Refusal):
            cluster.reduce_ancestry(invalid)

    def test_node_limits_and_identity_are_verified_before_start(self):
        cluster.admit_node(node(), node()["Image"])
        for field, value in [("Memory", 0), ("MemorySwap", -1), ("NanoCpus", 1000000000), ("PidsLimit", 0)]:
            invalid = node(); invalid["HostConfig"][field] = value
            with self.assertRaises(cluster.Refusal):
                cluster.admit_node(invalid, node()["Image"])
        for invalid in [dict(node(), Image="wrong"), dict(node(), State={"Running": True})]:
            with self.assertRaises(cluster.Refusal):
                cluster.admit_node(invalid, node()["Image"])

    def test_proxy_creates_inspects_then_starts(self):
        with tempfile.TemporaryDirectory() as directory:
            env = {"JITML_CLUSTER_REAL_DOCKER": "/docker", "JITML_CLUSTER_PROXY_WORK": directory,
                   "JITML_CLUSTER_NODE_IMAGE": node()["Image"]}
            with patch.dict(os.environ, env), patch.object(cluster.subprocess, "check_output", side_effect=["id", json.dumps([node()])]) as read, patch.object(cluster.subprocess, "check_call") as start, patch("builtins.print"):
                self.assertEqual(cluster.docker_proxy(["run", "--detach", "--name", "jitml-probe-control-plane", cluster.NODE_IMAGE]), 0)
                self.assertEqual(read.call_count, 2)
                self.assertIn("create", read.call_args_list[0].args[0])
                self.assertIn("--pids-limit=2048", read.call_args_list[0].args[0])
                self.assertNotIn("--detach", read.call_args_list[0].args[0])
                start.assert_called_once()
                self.assertTrue((Path(directory) / "node-prestart.json").is_file())

    def test_wrong_prestart_caps_and_unknown_helpers_never_start(self):
        with tempfile.TemporaryDirectory() as directory:
            env = {"JITML_CLUSTER_REAL_DOCKER": "/docker", "JITML_CLUSTER_PROXY_WORK": directory,
                   "JITML_CLUSTER_NODE_IMAGE": node()["Image"]}
            invalid = node(); invalid["HostConfig"]["MemorySwap"] = -1
            with patch.dict(os.environ, env), patch.object(cluster.subprocess, "check_output", side_effect=["id", json.dumps([invalid])]), patch.object(cluster.subprocess, "check_call") as start:
                with self.assertRaises(cluster.Refusal):
                    cluster.docker_proxy(["run", "--name", "jitml-probe-control-plane", cluster.NODE_IMAGE])
                start.assert_not_called()
            with patch.dict(os.environ, env), patch.object(cluster.subprocess, "check_output") as read:
                with self.assertRaises(cluster.Refusal):
                    cluster.docker_proxy(["run", "--name", "other", "busybox"])
                read.assert_not_called()

    def test_existing_profile_refuses_before_mutation(self):
        probe = cluster.ClusterProbe.__new__(cluster.ClusterProbe)
        probe.host_observation = Mock()
        probe.real_docker = "/docker"
        probe.command = Mock(return_value="default")
        probe.verify_context = Mock()
        probe.profiles = Mock(return_value=json.dumps({"name": cluster.PROFILE}))
        probe.run_controls = Mock()
        with patch.object(cluster.shutil, "which", return_value="/tool"), self.assertRaises(cluster.Refusal):
            probe.run()
        self.assertFalse(cluster.profile_is_absent(probe.profiles()))
        self.assertTrue(cluster.profile_is_absent(json.dumps({"name": "jitml"})))
        for raw in ["{}", "partial", *[json.dumps({"name": name}) for name in ["", " ", " jitml", "jitml "]], json.dumps({"name": cluster.PROFILE}) + "\n" + json.dumps({"name": cluster.PROFILE})]:
            with self.assertRaises(cluster.Refusal):
                cluster.profile_is_absent(raw)
        probe.run_controls.assert_not_called()
        self.assertFalse(any("start" in call.args[0] for call in probe.command.call_args_list))
        # Image preparation can change reserves. Refuse again immediately
        # before creation, with no start or owned-state mutation on failure.
        probe.host_observation = Mock(side_effect=[None, cluster.Refusal("late admission failed")])
        probe.require_fresh_profile = Mock()
        probe.docker = Mock(return_value="")
        probe.guest_budget = Mock()
        probe.run_controls = Mock()
        probe.prepare_images = Mock()
        probe.created = False
        probe.command.reset_mock()
        with patch.object(cluster.shutil, "which", return_value="/tool"), self.assertRaises(cluster.Refusal):
            probe.run()
        probe.prepare_images.assert_called_once()
        self.assertEqual([call.kwargs for call in probe.host_observation.call_args_list], [{"admission": True}] * 2)
        self.assertFalse(probe.created)
        self.assertFalse(any("start" in call.args[0] for call in probe.command.call_args_list))

    def test_cleanup_errors_are_retained_while_vm_retirement_is_attempted(self):
        with tempfile.TemporaryDirectory() as directory:
            probe = cluster.ClusterProbe.__new__(cluster.ClusterProbe)
            probe.cleanup_deadline = None
            probe.cluster_created = True
            probe.work = Path(directory)
            probe.context = "colima-" + cluster.PROFILE
            probe.kubeconfig = probe.work / "kubeconfig"
            probe.kubectl = Mock(side_effect=cluster.Refusal("pod reader failed"))
            probe.command = Mock(return_value="")
            probe.docker = Mock(return_value="")
            probe.created = False
            with patch.object(cluster.lifecycle.Probe, "retire") as retire, self.assertRaises(cluster.Refusal):
                probe.retire()
            retire.assert_called_once()
            self.assertIn("pod reader failed", (probe.work / "cluster-retirement.json").read_text())
            first = json.loads((probe.work / "cluster-retirement.jsonl").read_text())
            probe.kubectl = Mock(return_value="")
            with patch.object(cluster.lifecycle.Probe, "retire"):
                probe.retire()
            history = [json.loads(line) for line in (probe.work / "cluster-retirement.jsonl").read_text().splitlines()]
            self.assertEqual(history[0], first)
            self.assertEqual(len(history), 2)
            self.assertTrue(history[0]["failures"])
            self.assertFalse(history[1]["failures"])

    def test_producer_and_pod_image_identities_are_content_bound(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory); (root / "bootstrap").mkdir()
            for name in cluster.NAMES:
                (root / "bootstrap" / name).write_bytes(b"a\nb\n")
            before = cluster.producer_identity(root)
            path = root / "bootstrap" / cluster.NAMES[0]
            path.write_bytes(b"a\r\nb\r\n")
            self.assertEqual(cluster.producer_identity(root), before)
            path.write_bytes(b"changed")
            self.assertNotEqual(cluster.producer_identity(root), before)
            path.unlink(); path.symlink_to(root / "bootstrap" / cluster.NAMES[1])
            with self.assertRaises(cluster.Refusal):
                cluster.producer_identity(root)
            archive = root / "busybox.tar"
            config = json.dumps({"os": "linux", "architecture": "arm64"}).encode()
            digest = hashlib.sha256(config).hexdigest()
            def write_archive(config_name=None, reference=cluster.BUSYBOX):
                name = config_name or "blobs/sha256/" + digest
                manifest = json.dumps([{"Config": name, "RepoTags": [reference]}]).encode()
                with tarfile.open(archive, "w") as target:
                    for member_name, data in [("manifest.json", manifest), (name, config)]:
                        member = tarfile.TarInfo(member_name); member.size = len(data)
                        target.addfile(member, io.BytesIO(data))
            write_archive()
            self.assertEqual(cluster.archive_config_identity(archive, cluster.BUSYBOX, "linux/arm64"), "sha256:" + digest)
            with self.assertRaises(cluster.Refusal):
                cluster.archive_config_identity(archive, cluster.BUSYBOX, "linux/amd64")
            for options in [{"config_name": "blobs/sha256/" + "a" * 64}, {"config_name": "../config"}, {"reference": "other:tag"}]:
                write_archive(**options)
                with self.assertRaises(cluster.Refusal):
                    cluster.archive_config_identity(archive, cluster.BUSYBOX, "linux/arm64")
            probe = cluster.ClusterProbe.__new__(cluster.ClusterProbe)
            probe.node = "jitml-probe-control-plane"
            probe.platform = "linux/arm64"
            probe.images = {cluster.BUSYBOX: ("sha256:index", archive)}
            probe.docker = Mock()
            probe.load_pod_image()
            calls = probe.docker.call_args_list
            self.assertEqual(calls[0].args[:1], ("cp",))
            self.assertEqual(calls[1].args[:9], ("exec", "--privileged", probe.node, "ctr", "--namespace=k8s.io", "images", "import", "--platform", "linux/arm64"))
            self.assertNotIn("--all-platforms", calls[1].args)
            self.assertEqual(calls[2].args[:3], ("exec", probe.node, "rm"))
            probe.docker = Mock(side_effect=["", cluster.Refusal("real import failed")])
            with self.assertRaises(cluster.Refusal):
                probe.load_pod_image()

    def test_actual_runtime_must_be_empty_before_destructive_retirement_is_admitted(self):
        with tempfile.TemporaryDirectory() as directory:
            probe = cluster.ClusterProbe.__new__(cluster.ClusterProbe)
            probe.work = Path(directory)
            probe.data_written = True
            probe.docker = Mock(side_effect=["", "", ""])
            probe.require_empty_runtime()
            self.assertFalse(probe.data_written)
            for position in range(3):
                values = ["", "", ""]
                values[position] = "retained-state"
                probe.docker = Mock(side_effect=values)
                with self.assertRaises(cluster.Refusal):
                    probe.require_empty_runtime()
                self.assertTrue(probe.data_written)
                self.assertEqual(json.loads((probe.work / "fresh-runtime.json").read_text())["result"], "retained-state")
            probe.docker = Mock(side_effect=cluster.Refusal("incomplete Docker reader"))
            with self.assertRaises(cluster.Refusal):
                probe.require_empty_runtime()
            self.assertTrue(probe.data_written)
            self.assertEqual(json.loads((probe.work / "fresh-runtime.json").read_text())["reader"], "incomplete")

    def test_owned_offline_vm_state_refuses_without_reuse_or_deletion(self):
        with tempfile.TemporaryDirectory() as directory:
            probe = cluster.ClusterProbe.__new__(cluster.ClusterProbe)
            probe.work = Path(directory)
            probe.profiles = Mock(return_value="")
            home = probe.work / "colima"
            with patch.dict(os.environ, {"COLIMA_HOME": str(home)}):
                probe.require_fresh_profile()
                self.assertTrue(all(not row["present"] for row in json.loads((probe.work / "fresh-profile.json").read_text())))
                for path in [home / cluster.PROFILE, home / "_lima" / ("colima-" + cluster.PROFILE), home / "_lima" / "_disks" / ("colima-" + cluster.PROFILE)]:
                    path.mkdir(parents=True)
                    with self.assertRaises(cluster.Refusal):
                        probe.require_fresh_profile()
                    self.assertTrue(path.is_dir())
                    self.assertTrue(any(row["present"] for row in json.loads((probe.work / "fresh-profile.json").read_text())))
                    path.rmdir()

    def test_dangling_owned_profile_link_is_not_fresh_storage(self):
        with tempfile.TemporaryDirectory() as directory:
            probe = cluster.ClusterProbe.__new__(cluster.ClusterProbe)
            probe.work = Path(directory)
            probe.profiles = Mock(return_value="")
            home = probe.work / "colima"; home.mkdir()
            path = home / cluster.PROFILE
            path.symlink_to(home / "missing")
            with patch.dict(os.environ, {"COLIMA_HOME": str(home)}), self.assertRaises(cluster.Refusal):
                probe.require_fresh_profile()
            self.assertTrue(path.is_symlink())

    def test_failed_guest_reserve_retains_the_failed_sample(self):
        probe = cluster.ClusterProbe.__new__(cluster.ClusterProbe)
        probe.step = "window"
        probe.observations = io.StringIO()
        probe.failed_observation = None
        probe.next_guest_observation = 0
        passing = "2097152\nFilesystem 1024-blocks Used Available Capacity Mounted\n/dev/disk 30000000 10000000 20000000 34% /var/lib/docker\n"
        failing = passing.replace("2097152", "512000")
        with patch.object(cluster.subprocess, "run", side_effect=[subprocess.CompletedProcess([], 0, raw, "") for raw in [passing, failing]]):
            probe.observe_guest_reserves()
            with self.assertRaises(cluster.Refusal):
                probe.observe_guest_reserves()
        self.assertEqual(probe.failed_observation["result"], "reserve-failed")
        self.assertEqual(probe.failed_observation["available_memory_bytes"], 512000 * 1024)
        self.assertEqual(probe.failed_observation["inputs"]["guest-reserves"]["stdout"], failing)
        self.assertEqual(json.loads(probe.observations.getvalue().splitlines()[-1]), probe.failed_observation)
        probe.cluster_runtime_ready = False
        probe.root = Path(".")
        with patch.object(cluster.lifecycle.Probe, "host_observation"), patch.object(cluster.subprocess, "run", side_effect=[subprocess.CompletedProcess([], 0, raw, "") for raw in [str(64 * cluster.GIB), "System-wide memory free percentage: 21%\n"]]), patch.object(cluster.shutil, "disk_usage", return_value=Mock(free=200 * cluster.GIB)), self.assertRaises(cluster.Refusal):
            probe.host_observation(admission=True)
        self.assertEqual(probe.failed_observation["result"], "reserve-failed")
        self.assertEqual(probe.failed_observation["free_percent"], 21)
        self.assertEqual(probe.failed_observation["inputs"]["pressure"]["stdout"], "System-wide memory free percentage: 21%\n")

    def test_incomplete_guest_reader_is_distinct_from_failed_reserve(self):
        probe = cluster.ClusterProbe.__new__(cluster.ClusterProbe)
        probe.step = "window"
        probe.observations = io.StringIO()
        probe.failed_observation = None
        timeout = subprocess.TimeoutExpired(["reader"], 15, output=b"partial\xff", stderr=b"deadline")
        for response in [subprocess.CompletedProcess([], 0, "partial", "malformed"), subprocess.CompletedProcess([], 7, "partial", "reader failed"), timeout]:
            with patch.object(cluster.subprocess, "run", side_effect=[response]), self.assertRaises(cluster.Refusal):
                probe.observe_guest_reserves()
            failed = probe.failed_observation
            self.assertEqual(failed["reader"], "incomplete")
            self.assertEqual(failed["result"], "reader-incomplete")
            self.assertIn("error", failed)
            entry = failed["inputs"]["guest-reserves"]
            self.assertEqual(entry["exit"], None if response is timeout else response.returncode)
            self.assertEqual(entry["stderr"], "deadline" if response is timeout else response.stderr)
            self.assertEqual(entry["stdout"], "partial\\xff" if response is timeout else response.stdout)
            self.assertEqual(json.loads(probe.observations.getvalue().splitlines()[-1]), failed)
        probe.cluster_runtime_ready = False
        probe.root = Path(".")
        for response in [subprocess.CompletedProcess([], 0, "partial", "malformed"), subprocess.CompletedProcess([], 7, "partial", "reader failed"), timeout]:
            with patch.object(cluster.lifecycle.Probe, "host_observation"), patch.object(cluster.subprocess, "run", side_effect=[subprocess.CompletedProcess([], 0, str(64 * cluster.GIB), ""), response]), self.assertRaises(cluster.Refusal):
                probe.host_observation(admission=True)
            self.assertEqual(probe.failed_observation["result"], "reader-incomplete")
            entry = probe.failed_observation["inputs"]["pressure"]
            self.assertEqual(entry["exit"], None if response is timeout else response.returncode)
            self.assertEqual(entry["stderr"], "deadline" if response is timeout else response.stderr)
            self.assertEqual(entry["stdout"], "partial\\xff" if response is timeout else response.stdout)

    def test_scheduler_admission_uses_actual_taints_and_resource_quantities(self):
        self.assertEqual(cluster.quantity("1536Mi"), 1536 * 1024 ** 2)
        self.assertEqual(cluster.quantity("1500m"), cluster.Fraction(3, 2))
        for raw in ["", "NaN", "1.5", "-1", "8 GB", "1Gi "]:
            with self.assertRaises(cluster.Refusal):
                cluster.quantity(raw)
        probe = cluster.ClusterProbe.__new__(cluster.ClusterProbe)
        probe.node = "jitml-probe-control-plane"
        empty = json.dumps({"spec": {}})
        tainted = json.dumps({"spec": {"taints": [{"key": "node-role.kubernetes.io/control-plane", "effect": "NoSchedule"}]}})
        probe.kubectl = Mock(return_value=empty)
        probe.allow_control_plane_scheduling()
        probe.kubectl.assert_called_once_with("get", "node", probe.node, "-o", "json")
        probe.kubectl = Mock(side_effect=[tainted, "", empty])
        probe.allow_control_plane_scheduling()
        self.assertEqual(probe.kubectl.call_args_list[1].args, ("taint", "node", probe.node, "node-role.kubernetes.io/control-plane-"))
        for response in [cluster.Refusal("taint mutation failed"), ""]:
            probe.kubectl = Mock(side_effect=[tainted, response, tainted])
            with self.assertRaises(cluster.Refusal):
                probe.allow_control_plane_scheduling()
        for invalid in [{}, {"spec": None}, {"spec": {"taints": None}}, {"spec": {"taints": [{}]}}]:
            probe.kubectl = Mock(return_value=json.dumps(invalid))
            with self.assertRaises(cluster.Refusal):
                probe.allow_control_plane_scheduling()


if __name__ == "__main__":
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(ClusterControls)
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    if result.wasSuccessful():
        print("cluster-controls-ok " + str(result.testsRun))
    raise SystemExit(0 if result.wasSuccessful() else 1)
