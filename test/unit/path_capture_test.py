"""Independent refusal controls for the local path-control receipt reader."""

import importlib.util
import json
import os
from pathlib import Path
import sys
import tempfile
from unittest.mock import MagicMock, patch

root = Path.cwd()
spec = importlib.util.spec_from_file_location("capture", root / "bootstrap/capture-path-controls.py")
capture = importlib.util.module_from_spec(spec)
spec.loader.exec_module(capture)

def process_retired(pid):
    try:
        status = Path(f"/proc/{pid}/stat").read_text()
    except (FileNotFoundError, ProcessLookupError):
        return True
    return status.split(") ", 1)[1].startswith("Z ")


# A process can disappear after lookup and before the actual procfs read.
# Other read errors and still-running processes must never count as retired.
for vanished in (FileNotFoundError(), ProcessLookupError()):
    with patch.object(Path, "read_text", side_effect=vanished):
        assert process_retired(12345)
with patch.object(Path, "read_text", return_value="12345 (fixture) Z 1"):
    assert process_retired(12345)
with patch.object(Path, "read_text", return_value="12345 (fixture) S 1"):
    assert not process_retired(12345)
with patch.object(Path, "read_text", side_effect=PermissionError("denied")):
    try:
        process_retired(12345)
    except PermissionError:
        pass
    else:
        raise AssertionError("an unreadable process was called retired")


with tempfile.TemporaryDirectory() as temp:
    fake = Path(temp)
    for name in capture.SOURCES:
        path = fake / name
        path.parent.mkdir(parents=True, exist_ok=True)
        source = "class GeneratedPathGuardTests:\n    def test_one(self): pass\n"
        path.write_text(source if name == capture.CONTROL else "fixture")

    output = b"test_one (__main__.GeneratedPathGuardTests.test_one) ... ok\nRan 1 tests in 0.01s\nOK\n"

    def run(*args, **kwargs):
        return b"", output, 0, "completed"

    def refuses():
        try:
            capture.verify()
        except (ValueError, OSError):
            return
        raise AssertionError("tampered evidence passed")

    old = Path.cwd()
    os.chdir(fake)
    try:
        with patch.object(capture, "ROOT", fake), patch.object(capture, "run_owned", side_effect=run):
            assert capture.capture() == 0
            assert capture.verify() == 0
            directory = fake / ".build/runtime/path-controls"
            receipt = directory / "result.json"
            original = receipt.read_bytes()
            log = (directory / "stderr.log").read_bytes()

            (directory / "stderr.log").write_bytes(log + b"tampered")
            refuses()
            (directory / "stderr.log").write_bytes(log)
            (fake / capture.SOURCES[1]).write_text("changed")
            refuses()
            (fake / capture.SOURCES[1]).write_text("fixture")
            for key, value in (("exit_code", True), ("successful_cases", []), ("command", ["other"])):
                record = json.loads(original)
                record[key] = value
                receipt.write_text(json.dumps(record))
                refuses()
            receipt.write_bytes(b'{"complete":true,"complete":true}')
            refuses()
            receipt.write_bytes(original)
            assert capture.verify() == 0
        program = (
            "import subprocess,sys,time; "
            "p=subprocess.Popen([sys.executable,'-c','import time; time.sleep(60)']); "
            "print(p.pid,flush=True); time.sleep(60)"
        )
        stdout, _, code, termination = capture.run_owned([sys.executable, "-c", program], fake, 1)
        assert code is None and termination == "timeout-group-kill-sent-child-reaped"
        descendant = int(stdout.strip())
        assert process_retired(descendant)
        interrupted = MagicMock(pid=12345)
        interrupted.communicate.side_effect = [KeyboardInterrupt(), (b"partial", b"error")]
        with patch.object(capture.subprocess, "Popen", return_value=interrupted), patch.object(capture.os, "killpg") as stop:
            stdout, stderr, code, termination = capture.run_owned(["fixture"], fake, 1)
        stop.assert_called_once_with(12345, capture.signal.SIGKILL)
        assert (stdout, stderr, code, termination) == (b"partial", b"error", None, "interrupted-group-kill-sent-child-reaped")
        failed_stop = MagicMock(pid=12346)
        failed_stop.communicate.side_effect = [capture.subprocess.TimeoutExpired("fixture", 1), (b"partial", b"error")]
        with patch.object(capture.subprocess, "Popen", return_value=failed_stop), patch.object(capture.os, "killpg", side_effect=PermissionError("denied")):
            _, _, code, termination = capture.run_owned(["fixture"], fake, 1)
        failed_stop.kill.assert_called_once()
        assert code is None and termination.startswith("timeout-group-stop-failed:") and termination.endswith("-child-reaped")
    finally:
        os.chdir(old)

print("reader tampering, process-group retirement and interruption controls passed")
