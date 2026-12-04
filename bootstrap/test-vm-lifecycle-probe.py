#!/usr/bin/env python3
"""Hermetic controls for the explicit operator; no VM is started here."""
import importlib.util
import io
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import tarfile
import types
import unittest
from unittest.mock import Mock, patch

ROOT = Path(__file__).resolve().parent.parent
SPEC = importlib.util.spec_from_file_location("vm_probe", ROOT / "bootstrap/vm-lifecycle-probe.py")
PROBE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(PROBE)


class ProbeControls(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.subject = object.__new__(PROBE.Probe)
        self.subject.work = Path(self.temporary.name) / "attempt.fixture"
        self.subject.work.mkdir()
        self.subject.helper_only = True
        self.subject.image = "sha256:" + "a" * 64
        self.subject.helper_count = 0
        self.subject.current_helper = None
        self.subject.created = False
        self.subject.cleanup_deadline = None
        self.subject.global_context = None
        self.subject.data_written = False
        self.subject.recovery_verified = False
        self.subject.restored_verified = False
        self.subject.publication = None
        self.subject.publication_invalidated = False
        self.subject.guest_budget = Mock()

    def helper_data(self):
        return {"Image": self.subject.image, "HostConfig": {
            "NanoCpus": 500000000, "Memory": PROBE.MEMORY, "MemorySwap": PROBE.MEMORY,
            "PidsLimit": 64, "Tmpfs": {"/tmp": "rw,nosuid,nodev,size=" + str(PROBE.TMPFS)}},
            "State": {"ExitCode": 0, "OOMKilled": False}}

    def test_wrong_actual_limits_refuse_before_start(self):
        calls = []
        data = self.helper_data()
        data["HostConfig"]["Memory"] += 1
        def docker(*args, **_kwargs):
            calls.append(args)
            return "container-id" if args[0] == "create" else json.dumps([data])
        self.subject.docker = docker
        with self.assertRaisesRegex(PROBE.Refusal, "before start"):
            self.subject.helper("echo body")
        self.assertFalse(any(args[0] == "start" for args in calls))

    def test_success_verifies_before_start_and_retires(self):
        calls = []
        def docker(*args, **_kwargs):
            calls.append(args)
            if args[0] == "create":
                return "container-id"
            if args[0] == "inspect":
                return json.dumps([self.helper_data()])
            return "body-ok"
        self.subject.docker = docker
        self.assertEqual(self.subject.helper("echo body"), "body-ok")
        self.assertLess(next(i for i, args in enumerate(calls) if args[0] == "inspect"),
                        next(i for i, args in enumerate(calls) if args[0] == "start"))
        self.assertEqual(calls[-1][0], "rm")
        self.assertIsNone(self.subject.current_helper)
        self.assertEqual(self.subject.helper_count, 1)
        created = calls[0]
        for flag in ["--pull=never", "--cpus=0.5", "--memory=536870912", "--memory-swap=536870912", "--pids-limit=64"]:
            self.assertIn(flag, created)

    def test_stop_failure_still_attempts_delete_and_keeps_failure(self):
        self.subject.created = True
        self.subject.profiles = lambda: ""
        calls = []
        def command(args, **_kwargs):
            calls.append(args)
            if "stop" in args:
                raise PROBE.Refusal("stop refused")
            return ""
        self.subject.command = command
        with self.assertRaisesRegex(PROBE.Refusal, "stop refused"):
            self.subject.retire()
        self.assertTrue(any("delete" in args for args in calls))
        self.assertFalse(self.subject.created)
        result = json.loads((self.subject.work / "retirement.json").read_text())
        self.assertTrue(result["failures"])

    def test_existing_profile_refuses_without_start(self):
        self.subject.helper_only = False
        self.subject.host_observation = Mock()
        self.subject.verify_context = Mock()
        self.subject.profiles = lambda: json.dumps({"name": PROBE.PROFILE})
        self.subject.command = Mock(side_effect=["colima-jitml", ""])
        with patch.object(PROBE.shutil, "which", return_value="/operator/tool"), self.assertRaisesRegex(PROBE.Refusal, "already exists"):
            self.subject.run()
        self.assertFalse(self.subject.created)
        self.assertFalse(any("start" in call.args[0] for call in self.subject.command.call_args_list))

    def test_unproved_original_data_stops_without_destructive_delete(self):
        self.subject.created = True
        self.subject.data_written = True
        self.subject.profiles = lambda: json.dumps({"name": PROBE.PROFILE})
        self.subject.command = Mock(return_value="")
        for archive_proved in [False, True]:
            self.subject.recovery_verified = archive_proved
            with self.assertRaisesRegex(PROBE.Refusal, "unproved original data retained"):
                self.subject.retire()
            commands = [call.args[0] for call in self.subject.command.call_args_list]
            self.assertTrue(any("stop" in args for args in commands))
            self.assertFalse(any("delete" in args for args in commands))
            self.assertTrue(self.subject.created)

    def archive(self, payload, name="./original.txt"):
        path = self.subject.work / "recovery.tar"
        with tarfile.open(path, "w") as archive:
            entry = tarfile.TarInfo(name)
            entry.size = len(payload)
            archive.addfile(entry, io.BytesIO(payload))
        return path

    def test_recovery_retains_and_verifies_exact_original_data(self):
        payload = "".join(str(value) + "\n" for value in range(1, 5001)).encode()
        self.archive(payload)
        digest = PROBE.hashlib.sha256(payload).hexdigest()
        self.subject.verify_recovery(digest)
        self.assertTrue(self.subject.recovery_verified)
        self.assertEqual(json.loads((self.subject.work / "recovery.json").read_text())["original_sha256"], digest)

    def test_changed_original_data_cannot_authorize_deletion(self):
        payload = b"different original data\n"
        self.archive(payload)
        with self.assertRaisesRegex(PROBE.Refusal, "does not match"):
            self.subject.verify_recovery(PROBE.hashlib.sha256(payload).hexdigest())
        self.assertFalse(self.subject.recovery_verified)

    def test_unsafe_archive_identity_cannot_authorize_deletion(self):
        self.archive(b"unsafe", "../original.txt")
        with self.assertRaisesRegex(PROBE.Refusal, "unexpected original-data identities"):
            self.subject.verify_recovery("a" * 64)
        self.assertFalse(self.subject.recovery_verified)

    def test_missing_and_oversize_archives_cannot_authorize_deletion(self):
        with self.assertRaisesRegex(PROBE.Refusal, "missing, unsafe or over allocation"):
            self.subject.verify_recovery("a" * 64)
        (self.subject.work / "recovery.tar").write_bytes(b"x" * 1048577)
        with self.assertRaisesRegex(PROBE.Refusal, "missing, unsafe or over allocation"):
            self.subject.verify_recovery("a" * 64)
        self.assertFalse(self.subject.recovery_verified)

    def publication_subject(self):
        self.subject.recovery_verified = True
        self.subject.endpoint = "unix:///owned/jitml-probe/docker.sock"
        self.subject.ready = "observed-server"
        return self.subject

    def test_publication_is_read_back_and_actually_invalidated(self):
        subject = self.publication_subject()
        subject.publish("a" * 64)
        self.assertTrue(subject.publication.exists())
        subject.invalidate_publication()
        self.assertFalse(subject.publication.exists())
        self.assertTrue(subject.publication_invalidated)
        self.assertEqual((subject.work / "publication.invalidated.json").read_bytes(), subject.publication_bytes)

    def test_missing_and_changed_publication_refuse_invalidation_claim(self):
        subject = self.publication_subject()
        subject.publish("a" * 64)
        subject.publication.write_bytes(b"changed")
        with self.assertRaisesRegex(PROBE.Refusal, "publication changed"):
            subject.invalidate_publication()
        subject.publication.unlink()
        with self.assertRaisesRegex(PROBE.Refusal, "publication is missing"):
            subject.invalidate_publication()
        self.assertFalse(subject.publication_invalidated)

    def test_missing_canonical_application_image_is_never_pulled_or_built(self):
        self.subject.docker = Mock(side_effect=PROBE.Refusal("image absent"))
        with self.assertRaisesRegex(PROBE.Refusal, "image absent"):
            self.subject.prepare_image()
        self.subject.docker.assert_called_once_with("image", "inspect", "jitml:local")

    def test_cached_application_image_uses_immutable_observed_identity(self):
        self.subject.docker = Mock(return_value=json.dumps([{"Id": "sha256:" + "b" * 64, "Size": 20 * PROBE.GIB}]))
        self.subject.prepare_image()
        self.assertEqual(self.subject.image, "sha256:" + "b" * 64)
        self.subject.docker.assert_called_once_with("image", "inspect", "jitml:local")

    def test_control_preflight_partitions_owners_and_restores_mode_on_failure(self):
        self.subject.root = ROOT
        self.subject.prepare_image = Mock()
        self.subject.helper = Mock(return_value="")
        self.subject.helper_only = True
        self.subject.run_controls()
        self.assertTrue(self.subject.helper_only)
        self.assertTrue(self.subject.controls_passed)
        self.assertEqual(self.subject.control_count, len(PROBE.HELPER_CONTROLS))
        command, *mounts = self.subject.helper.call_args.args
        self.assertNotIn("ProbeControls.test_unproved_original_data_stops_without_destructive_delete", command)
        self.assertIn("ProbeControls.test_wrong_actual_limits_refuse_before_start", command)
        self.assertIn(str(ROOT / "bootstrap") + ":/probe/bootstrap:ro", mounts)
        self.subject.helper.side_effect = PROBE.Refusal("control failed")
        with self.assertRaisesRegex(PROBE.Refusal, "control failed"):
            self.subject.run_controls()
        self.assertTrue(self.subject.helper_only)
        self.assertFalse(self.subject.controls_passed)
        self.assertEqual(self.subject.control_count, 0)

    def host_subject(self):
        self.subject.root = Path(self.temporary.name)
        self.subject.observations = io.StringIO()
        self.subject.step = "measurement"
        self.subject.failed_observation = None
        return self.subject

    def test_incomplete_reader_is_not_a_failed_reserve(self):
        outcomes = [
            subprocess.TimeoutExpired("memory_pressure", 10, output=b"partial-pressure", stderr=b"partial-error"),
            types.SimpleNamespace(returncode=7, stdout="failed-pressure", stderr="reader-error"),
            types.SimpleNamespace(returncode=0, stdout="malformed-pressure", stderr="reader-warning"),
        ]
        for outcome in outcomes:
            with self.subTest(outcome=repr(outcome)):
                subject = self.host_subject()
                action = {"side_effect": outcome} if isinstance(outcome, Exception) else {"return_value": outcome}
                with patch.object(PROBE.sys, "platform", "darwin"), patch.object(PROBE.subprocess, "run", **action):
                    with self.assertRaisesRegex(PROBE.Refusal, "reader incomplete"):
                        subject.host_observation()
                observed = subject.failed_observation
                self.assertEqual(observed["result"], "reader-incomplete")
                self.assertEqual(observed["reader"], "incomplete")
                pressure = observed["inputs"]["pressure"]
                if isinstance(outcome, Exception):
                    self.assertIsNone(pressure["exit"])
                    self.assertEqual(pressure["stdout"], "partial-pressure")
                    self.assertEqual(pressure["stderr"], "partial-error")
                else:
                    self.assertEqual(pressure["exit"], outcome.returncode)
                    self.assertEqual(pressure["stdout"], outcome.stdout)
                    self.assertEqual(pressure["stderr"], outcome.stderr)
                self.assertEqual(json.loads(subject.observations.getvalue()), observed)

        subject = self.host_subject()
        with patch.object(PROBE.sys, "platform", "linux"), patch.object(PROBE.Path, "read_text", return_value="partial-meminfo"):
            with self.assertRaisesRegex(PROBE.Refusal, "reader incomplete"):
                subject.host_observation()
        self.assertEqual(subject.failed_observation["inputs"]["meminfo"]["stdout"], "partial-meminfo")
        self.assertEqual(subject.failed_observation["result"], "reader-incomplete")

    def test_failed_sample_is_retained_with_its_actual_value(self):
        subject = self.host_subject()
        responses = [types.SimpleNamespace(returncode=0, stdout=value, stderr="") for value in
                     ["System-wide memory free percentage: 71%", "used = 0.00M", str(64 * PROBE.GIB)]]
        with patch.object(PROBE.sys, "platform", "darwin"), patch.object(PROBE.subprocess, "run", side_effect=responses), patch.object(PROBE.shutil, "disk_usage", return_value=types.SimpleNamespace(free=1)):
            with self.assertRaisesRegex(PROBE.Refusal, "reserve failed"):
                subject.host_observation()
        self.assertEqual(subject.failed_observation["result"], "reserve-failed")
        self.assertEqual(subject.failed_observation["host_free_bytes"], 1)
        self.assertEqual(subject.failed_observation["inputs"]["pressure"]["stdout"], responses[0].stdout)
        self.assertEqual(json.loads(subject.observations.getvalue())["host_free_bytes"], 1)

        subject = self.host_subject()
        meminfo = "MemTotal: 67108864 kB\nMemAvailable: 50000000 kB\nSwapTotal: 0 kB\nSwapFree: 0 kB\n"
        with patch.object(PROBE.sys, "platform", "linux"), patch.object(PROBE.Path, "read_text", return_value=meminfo), patch.object(PROBE.shutil, "disk_usage", return_value=types.SimpleNamespace(free=1)):
            with self.assertRaisesRegex(PROBE.Refusal, "reserve failed"):
                subject.host_observation()
        self.assertEqual(subject.failed_observation["inputs"]["meminfo"]["stdout"], meminfo)
        self.assertEqual(subject.failed_observation["host_free_bytes"], 1)

    def test_producer_identity_changes_and_rejects_links(self):
        root = Path(self.temporary.name)
        directory = root / "bootstrap"
        directory.mkdir()
        for name in ["vm-lifecycle-probe.sh", "vm-lifecycle-probe.py", "test-vm-lifecycle-probe.py"]:
            shutil.copy(ROOT / "bootstrap" / name, directory / name)
        before = PROBE.producer_identity(root)
        with (directory / "vm-lifecycle-probe.py").open("a") as target:
            target.write("\n# mutation\n")
        self.assertNotEqual(before, PROBE.producer_identity(root))
        (directory / "vm-lifecycle-probe.sh").unlink()
        (directory / "vm-lifecycle-probe.sh").symlink_to(directory / "vm-lifecycle-probe.py")
        with self.assertRaisesRegex(RuntimeError, "invalid producer"):
            PROBE.producer_identity(root)


if __name__ == "__main__":
    unittest.main()
