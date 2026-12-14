"""Rootless Linux subset. Persist the whole plan before starting it."""
import ctypes
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import tempfile
import time
import uuid

from audit_checks import (CORE, ENGINE, FLAGS, PREVIEW, SUITES, check_engine,
                          check_retained, pcm, tool, verify_rules)
from provenance import ROOT, digest, manifest, preflight

EXT = "res://addons/chord_lover/chord_lover.gdextension"
KNOWN = {
    f"ERROR: Error loading extension: '{EXT}'.",
    f"ERROR: GDExtension dynamic library not found: '{EXT}'.",
    "ERROR: No GDExtension library found for current OS and architecture "
    f"(linux.x86_64) in configuration file: {EXT}",
}
PLAN = ["preflight", "snapshot", "compile", "archive", "link-tests", "native",
        "link-demo", "inputs", "render", "wav", "import", *SUITES, "artifacts", "smoke", "recordings"]


def check_output(code, output, marker=None, engine=False):
    if code:
        raise ValueError(f"exit {code}")
    if engine:
        for line in output.splitlines():
            line = re.sub(r"\x1b\[[0-9;]*m", "", line).strip()
            diagnostic = re.sub(r"\b0 errors?\b", "", line, flags=re.I)
            if line not in KNOWN and re.search(
                    r"\b(errors?|fatal|exception|crash(?:ed)?|failed|assertion|aborted|abort|"
                    r"segmentation fault|core dumped|sig(?:abrt|segv|bus|ill|fpe|kill)|"
                    r"bus error|illegal instruction|stack overflow|killed|caught signal)\b",
                    diagnostic, re.I):
                raise ValueError(line)
    if marker and marker not in output.splitlines():
        raise ValueError(f"missing {marker}")


def require(info):
    for name in ("git", "g++", "ar", "python3", "godot", "timeout", "tar"):
        if not info["tools"][name]:
            raise FileNotFoundError(name)
        tool(info, name)
    if info["tools"]["godot"]["version"] != ENGINE:
        raise ValueError(f"Godot {ENGINE} required")
    if info["capabilities"]["linux_mapping"]:
        raise ValueError("review Linux integration coverage before skipping")


def supervised(cmd, build, log):
    # Linux PR_SET_CHILD_SUBREAPER. GNU timeout can itself die from the
    # group KILL, leaving grandchildren to an init that never reaps them.
    if ctypes.CDLL(None).prctl(36, 1, 0, 0, 0):
        raise OSError("cannot supervise process group")
    with log.open("xb") as out:
        proc = subprocess.Popen(cmd, stdout=out, stderr=subprocess.STDOUT,
                                cwd=build, start_new_session=True)
        try:
            return proc.wait()
        finally:
            # Also stop remaining group members on interruption or early exit.
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            proc.wait(timeout=5)
            deadline = time.monotonic() + 1
            while True:
                try:
                    pid, _ = os.waitpid(-proc.pid, os.WNOHANG)
                except ChildProcessError:
                    break
                if not pid:
                    if time.monotonic() >= deadline:
                        raise TimeoutError("process group did not stop")
                    time.sleep(0.01)


def audit(work):
    checks = {name: dict(status="BLOCKED", reason="not reached", expected="exit 0")
              for name in PLAN}
    for name in ("smoke", "recordings"):
        checks[name].update(status="SKIPPED", reason="no Linux mapping", expected="Windows integration")
    record = dict(id=str(uuid.uuid4()), utc=datetime.now(timezone.utc).isoformat(),
                  checks=checks, environment={}, artifacts={},
                  missing=["Windows", "Android build/export/device", "human listening", "iOS",
                           "Release and sanitizers"],
                  limitations="Linux subset only. No extension loaded or behavioral baseline.")
    info = record["environment"]
    build = work / "build"
    build.mkdir()

    def save():
        tmp = work / "pending"
        tmp.write_text(json.dumps(record, indent=2))
        tmp.replace(work / "run.json")

    def step(name, action, expected):
        item = checks[name]
        item.update(expected=expected, reason="interrupted")
        save()
        try:
            action()
        except (Exception, KeyboardInterrupt) as exc:
            item.update(status="BLOCKED" if isinstance(exc, FileNotFoundError) else "FAIL",
                        reason=str(exc) or type(exc).__name__)
            raise
        else:
            item.update(status="PASS", reason="matched")
            print("PASS", name, flush=True)
        finally:
            save()

    def run(name, args, seconds=120, marker=None, engine=False):
        log = build / (name + ".log")

        def execute():
            executable = args[0] if args[0].startswith("./") else tool(info, args[0])
            cmd = [tool(info, "timeout"), "--kill-after=2s", str(seconds), executable, *args[1:]]
            checks[name]["command"] = cmd
            if name == "icon" and os.path.lexists(build / PREVIEW):
                raise ValueError("stale preview")
            save()
            try:
                code = supervised(cmd, build, log)
                checks[name]["exit"] = code
            finally:
                if log.is_file():
                    checks[name]["log_sha256"] = digest(log)
            output = log.read_text(errors="replace")
            check_output(code, output, marker, engine)
            if engine:
                check_engine(name, output, work, info)

        step(name, execute, "exit 0" + (" without unexpected errors" if engine else "")
             + (" and " + marker if marker else ""))

    def inspect():
        preflight(info)
        require(info)
        info.update(free_bytes=shutil.disk_usage(work).free, uid=os.getuid())
        if os.getuid() == 0 or info["arch"] != "x86_64" or not info["system"].startswith("Linux"):
            raise ValueError("requires rootless Linux x86_64")

    def snapshot():
        for folder in ("native", "godot"):
            shutil.copytree(ROOT / folder, work / folder, symlinks=True)
            observed = manifest(work / folder)
            expected = {k[len(folder)+1:]: v for k, v in info["files"].items()
                        if k.startswith(folder + "/")}
            if observed != expected:
                raise ValueError("snapshot mismatch")

    def compiler_inputs():
        record["compiler_inputs"], record["rules"] = verify_rules(build, info)

    def validate_wav():
        checks["wav"]["sha256"] = pcm(build / "demo.wav")

    save()
    step("preflight", inspect, "clean verified revision and required tools")
    step("snapshot", snapshot, "exact native and godot manifests")
    flags = ["g++", *FLAGS, "-MD"]
    run("compile", flags + ["-c"] + [f"../native/src/{s}.cpp" for s in CORE])
    run("archive", ["ar", "rcs", "core.a"] + [s + ".o" for s in CORE])
    run("link-tests", flags + ["../native/tests/core_tests.cpp", "core.a", "-o", "core_tests"])
    run("native", ["./core_tests"], marker="All chord_lover core tests passed.")
    run("link-demo", flags + ["../native/tools/render_demo.cpp", "core.a", "-o", "render_demo"])
    step("inputs", compiler_inputs, "six depfiles, verified local inputs and hashed system headers")
    run("render", ["./render_demo", "demo.wav"], 60)
    step("wav", validate_wav, "240000 non-silent stereo frames, 48 kHz PCM16")
    godot = ["godot", "--headless", "--path", str(work / "godot")]
    run("import", godot + ["--editor", "--import"], 90, engine=True)
    for suite, label in SUITES.items():
        run(suite, godot + ["--verbose", "--script", f"res://tests/{suite}_test.gd"], 90,
            f"Chord Lover {label} passed.", True)

    def collect():
        record["artifacts"] = manifest(build)
        record["generated"] = manifest(work / "godot" / ".godot")

        check_retained(record, build)
        save()
        require(info)
        for folder in ("native", "godot"):
            for name, value in info["files"].items():
                if name.startswith(folder + "/") and digest(work / name) != value:
                    raise ValueError(f"changed snapshot {name}")
        # Re-read the persisted evidence immediately before granting credit.
        check_retained(json.loads((work / "run.json").read_text()), build)

    step("artifacts", collect, "validated WAV, logs, inputs and retained SHA-256 manifests")
    print("SKIPPED smoke and recordings (no Linux mapping)\nPASS Linux subset")


if __name__ == "__main__":
    work = Path(tempfile.mkdtemp(prefix="chord-audit.", dir="/tmp"))
    print(work / "run.json", flush=True)
    for key in ("HOME", "TMPDIR", "TMP", "TEMP", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "XDG_DATA_HOME"):
        (work / key).mkdir()
        os.environ[key] = str(work / key)
    for key in ("CPATH", "CPLUS_INCLUDE_PATH", "LIBRARY_PATH", "GCC_EXEC_PREFIX", "COMPILER_PATH",
                "CFLAGS", "CXXFLAGS", "CPPFLAGS", "LDFLAGS", "DEPENDENCIES_OUTPUT",
                "SUNPRO_DEPENDENCIES", "GCC_COMPARE_DEBUG", "GCC_EXTRA_DIAGNOSTIC_OUTPUT"):
        os.environ.pop(key, None)
    signal.signal(signal.SIGTERM, signal.default_int_handler)
    audit(work)
