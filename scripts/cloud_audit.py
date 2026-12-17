"""Rootless Linux subset. Persist the whole plan before starting it."""
import ctypes
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile
import time
import uuid

from audit_checks import (CONSUMES, PRODUCTS, REQUIRED_CHECKS, SKIP, SUITES, UNITS,
                          check_output, check_retained, command, expectation, hashes, pcm,
                          read_record, read_rules, require, snapshot_files, validate_log, verify_rules)
from provenance import ROOT, digest, manifest, preflight


PLAN = list(REQUIRED_CHECKS)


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
        checks[name] = SKIP.copy()
    record = dict(id=str(uuid.uuid4()), utc=datetime.now(timezone.utc).isoformat(),
                  state="incomplete", build_directory=str(work / "build"),
                  checks=checks, environment={}, artifacts={}, rules={},
                  compiler_inputs={"local": {}, "system": {}, "generated": {}},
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

    def step(name, action):
        item = checks[name]
        item.update(expected=expectation(name), reason="interrupted")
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

    produced = {}

    def run(name):
        log = build / (name + ".log")
        item = checks[name]

        def execute():
            cmd = command(name, build, info)
            item["command"] = cmd
            if name in CONSUMES:
                item["consumed"] = hashes(build, CONSUMES[name])
                if any(produced[path] != value for path, value in item["consumed"].items()):
                    raise ValueError(f"changed input to {name}")
            for path in PRODUCTS.get(name, ()):
                if os.path.lexists(build / path):
                    raise ValueError(f"stale output {path}")
            save()
            try:
                code = supervised(cmd, build, log)
                item["exit"] = code
            finally:
                if log.is_file():
                    item["log_sha256"] = digest(log)
            validate_log(name, code, log.read_text(errors="replace"), build, info)
            if name in PRODUCTS:
                item["produced"] = hashes(build, PRODUCTS[name])
                produced.update(item["produced"])
            if name in UNITS:
                inputs, rules = read_rules(build, info, UNITS[name])
                record["rules"].update(rules)
                for group, values in inputs.items():
                    saved = record["compiler_inputs"][group]
                    if any(k in saved and saved[k] != v for k, v in values.items()):
                        raise ValueError(f"changed compiler input at {name}")
                    saved.update(values)

        step(name, execute)

    def inspect():
        preflight(info)
        require(info)
        info.update(free_bytes=shutil.disk_usage(work).free, uid=os.getuid())
        if os.getuid() == 0 or info["arch"] != "x86_64" or not info["system"].startswith("Linux"):
            raise ValueError("requires rootless Linux x86_64")

    def snapshot():
        for folder in ("native", "godot"):
            shutil.copytree(ROOT / folder, work / folder, symlinks=True)
            if manifest(work / folder) != snapshot_files(info, folder):
                raise ValueError("snapshot mismatch")

    def compiler_inputs():
        if verify_rules(build, info) != (record["compiler_inputs"], record["rules"]):
            raise ValueError("changed compiler evidence")

    def validate_wav():
        checks["wav"]["sha256"] = pcm(build / "demo.wav")

    save()
    step("preflight", inspect)
    step("snapshot", snapshot)
    for name in ("compile", "archive", "link-tests", "native", "link-demo"):
        run(name)
    step("inputs", compiler_inputs)
    run("render")
    step("wav", validate_wav)
    run("import")
    for suite in SUITES:
        run(suite)

    checks["artifacts"].update(expected=expectation("artifacts"), reason="interrupted")
    save()
    # Keep the published state incomplete through validation, including SIGKILL.
    # Publish only the exact document read back and verified from disk.
    try:
        record["artifacts"] = manifest(build)
        record["generated"] = manifest(work / "godot" / ".godot")
        save()
        candidate = dict(record, state="complete", checks=dict(checks))
        candidate["checks"]["artifacts"] = dict(checks["artifacts"], status="PASS", reason="matched")
        pending = work / "completed.pending"
        pending.write_text(json.dumps(candidate, indent=2))
        staged_hash = digest(pending)
        staged = read_record(pending)
        if staged != candidate:
            raise ValueError("persisted audit differs from execution")
        check_retained(staged, build)
        if digest(pending) != staged_hash:
            raise ValueError("staged audit changed during validation")
        with (work / "run.sha256").open("x") as receipt:
            receipt.write(staged_hash + "\n")
        pending.replace(work / "run.json")
    except (Exception, KeyboardInterrupt) as exc:
        record["state"] = "incomplete"
        record["checks"]["artifacts"].update(status="FAIL", reason=str(exc) or type(exc).__name__)
        save()
        raise
    print("PASS artifacts")
    print("SKIPPED smoke and recordings (no Linux mapping)\nPASS Linux subset")


def main(work):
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


if __name__ == "__main__":
    main(Path(tempfile.mkdtemp(prefix="chord-audit.", dir="/tmp")))
