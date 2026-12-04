#!/usr/bin/env python3
"""Capture a local, source-bound run of the standalone path controls.

The result is diagnostic evidence, not a phase pass or a Windows observation.
Run in the project Linux container from the repository root. Raw output and the
receipt remain under .build; an owning gate must independently admit them.
"""

import ast
import hashlib
import json
import os
from pathlib import Path
import re
import signal
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]
SOURCES = (
    "bootstrap/capture-path-controls.py",
    "bootstrap/check-generated-paths.py",
    "bootstrap/check-path-lengths.sh",
    "test/unit/generated_path_guard_test.py",
)
CONTROL = SOURCES[-1]
CASE_LINE = re.compile(r"^(test_[A-Za-z0-9_]+) \(__main__\.GeneratedPathGuardTests\.\1\) \.\.\. ok$")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def cases_from_source(path):
    tree = ast.parse(path.read_bytes(), filename=str(path))
    classes = [n for n in tree.body if isinstance(n, ast.ClassDef) and n.name == "GeneratedPathGuardTests"]
    if len(classes) != 1:
        raise ValueError("expected exactly one GeneratedPathGuardTests class")
    names = [n.name for n in classes[0].body if isinstance(n, ast.FunctionDef) and n.name.startswith("test_")]
    if not names or len(names) != len(set(names)):
        raise ValueError("empty or duplicate control names")
    return sorted(names)


def successful_cases(stderr):
    lines = stderr.decode("utf-8", errors="strict").splitlines()
    return [match.group(1) for line in lines if (match := CASE_LINE.fullmatch(line))], lines


def no_duplicate_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("duplicate receipt key: " + key)
        result[key] = value
    return result


def run_owned(command, cwd, timeout):
    """Run one process group and retain partial output if its deadline expires."""
    process = subprocess.Popen(command, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, start_new_session=True)
    try:
        stdout, stderr = process.communicate(timeout=timeout)
        return stdout, stderr, process.returncode, "completed"
    except (subprocess.TimeoutExpired, KeyboardInterrupt) as first:
        reason = "timeout" if isinstance(first, subprocess.TimeoutExpired) else "interrupted"
        try:
            os.killpg(process.pid, signal.SIGKILL)
            stop = "group-kill-sent"
        except ProcessLookupError:
            stop = "group-already-absent"
        except OSError as error:
            stop = "group-stop-failed:" + str(error)
            try:
                process.kill()
            except ProcessLookupError:
                pass
        try:
            stdout, stderr = process.communicate(timeout=5)
            return stdout, stderr, None, reason + "-" + stop + "-child-reaped"
        except subprocess.TimeoutExpired as second:
            # No success can be inferred if descendants still hold the pipes.
            return (
                second.stdout or getattr(first, "stdout", None) or b"",
                second.stderr or getattr(first, "stderr", None) or b"",
                None,
                reason + "-" + stop + "-capture-incomplete",
            )


def verify():
    """Recheck the local capture; this does not establish a production gate."""
    if not Path("/.dockerenv").is_file() or Path.cwd().resolve() != ROOT:
        raise RuntimeError("path control verification requires the project container and repository root")
    directory = ROOT / ".build" / "runtime" / "path-controls"
    receipt_path = directory / "result.json"
    initial = receipt_path.read_bytes()
    record = json.loads(initial, object_pairs_hook=no_duplicate_keys)
    expected_keys = {"format", "command", "interpreter_sha256", "source_sha256", "expected_cases", "successful_cases", "exit_code", "termination", "stdout_sha256", "stderr_sha256", "complete"}
    if not isinstance(record, dict) or set(record) != expected_keys:
        raise ValueError("invalid receipt fields")
    interpreter = Path(sys.executable).resolve()
    before = {name: digest(ROOT / name) for name in SOURCES}
    interpreter_before = digest(interpreter)
    expected = cases_from_source(ROOT / CONTROL)
    stdout = (directory / "stdout.log").read_bytes()
    stderr = (directory / "stderr.log").read_bytes()
    observed, lines = successful_cases(stderr)
    valid = (
        record["format"] == "jitml-local-path-control-capture-v1"
        and record["command"] == [str(interpreter), "-I", CONTROL]
        and record["interpreter_sha256"] == interpreter_before
        and record["source_sha256"] == before
        and record["expected_cases"] == expected
        and record["successful_cases"] == observed
        and record["exit_code"] == 0 and type(record["exit_code"]) is int
        and record["termination"] == "completed"
        and record["stdout_sha256"] == hashlib.sha256(stdout).hexdigest()
        and record["stderr_sha256"] == hashlib.sha256(stderr).hexdigest()
        and record["complete"] is True
        and len(observed) == len(set(observed)) and sorted(observed) == expected
        and "OK" in lines and f"Ran {len(expected)} tests" in "\n".join(lines)
        and before == {name: digest(ROOT / name) for name in SOURCES}
        and interpreter_before == digest(interpreter)
        and initial == receipt_path.read_bytes()
    )
    if not valid:
        raise ValueError("path control capture is stale, incomplete or inconsistent")
    print(f"verified local path control capture: {len(observed)} cases")
    return 0


def capture():
    if not Path("/.dockerenv").is_file():
        raise RuntimeError("path control capture requires the project container")
    if Path.cwd().resolve() != ROOT:
        raise RuntimeError("run path control capture from the repository root")
    directory = ROOT / ".build" / "runtime" / "path-controls"
    directory.mkdir(parents=True, exist_ok=True)
    receipt = directory / "result.json"
    receipt.unlink(missing_ok=True)
    before = {name: digest(ROOT / name) for name in SOURCES}
    interpreter = Path(sys.executable).resolve()
    interpreter_before = digest(interpreter)
    expected = cases_from_source(ROOT / CONTROL)
    command = [str(interpreter), "-I", CONTROL]
    stdout, stderr, exit_code, termination = run_owned(command, ROOT, 120)
    (directory / "stdout.log").write_bytes(stdout)
    (directory / "stderr.log").write_bytes(stderr)
    after = {name: digest(ROOT / name) for name in SOURCES}
    interpreter_after = digest(interpreter)
    observed, lines = successful_cases(stderr)
    valid = (
        exit_code == 0
        and before == after
        and interpreter_before == interpreter_after
        and len(observed) == len(set(observed))
        and sorted(observed) == expected
        and "OK" in lines
        and f"Ran {len(expected)} tests" in "\n".join(lines)
    )
    record = {
        "format": "jitml-local-path-control-capture-v1",
        "command": command,
        "interpreter_sha256": interpreter_before,
        "source_sha256": before,
        "expected_cases": expected,
        "successful_cases": observed,
        "exit_code": exit_code,
        "termination": termination,
        "stdout_sha256": hashlib.sha256(stdout).hexdigest(),
        "stderr_sha256": hashlib.sha256(stderr).hexdigest(),
        "complete": valid,
    }
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=directory, delete=False) as handle:
        temporary = Path(handle.name)
        json.dump(record, handle, sort_keys=True, indent=2)
        handle.write("\n")
        handle.flush()
        os.fsync(handle.fileno())
    os.replace(temporary, receipt)
    print(f"path controls: {len(observed)}/{len(expected)}; complete={valid}; receipt={receipt.relative_to(ROOT)}")
    return 0 if valid else 1


if __name__ == "__main__":
    try:
        if sys.argv[1:] == ["--verify"]:
            sys.exit(verify())
        if sys.argv[1:]:
            raise ValueError("usage: capture-path-controls.py [--verify]")
        sys.exit(capture())
    except (OSError, SyntaxError, UnicodeError, ValueError, RuntimeError) as error:
        print(f"path control capture failed: {error}", file=sys.stderr)
        sys.exit(1)
