"""Rootless Linux subset. Persist the whole plan before starting it."""
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import signal
import subprocess
import tempfile
import uuid
import wave

from provenance import ROOT, digest, manifest, preflight

EXT = "res://addons/chord_lover/chord_lover.gdextension"
KNOWN = {
    f"ERROR: Error loading extension: '{EXT}'.",
    f"ERROR: GDExtension dynamic library not found: '{EXT}'.",
    "ERROR: No GDExtension library found for current OS and architecture "
    f"(linux.x86_64) in configuration file: {EXT}",
}
SUITES = {"gesture": "gesture tests", "icon": "app icon test", "sound_designer": "sound designer tests"}
PLAN = ["preflight", "snapshot", "compile", "archive", "link-tests", "native",
        "link-demo", "inputs", "render", "wav", "import", *SUITES, "artifacts", "smoke", "recordings"]


def check_output(code, output, marker=None, engine=False):
    if code:
        raise ValueError(f"exit {code}")
    if engine:
        for line in output.splitlines():
            if line not in KNOWN and re.search(r"\b(errors?|fatal|exception|crash|failed|assertion)\b", line, re.I):
                raise ValueError(line)
    if marker and marker not in output.splitlines():
        raise ValueError(f"missing {marker}")


def require(info):
    for name in ("git", "g++", "ar", "python3", "godot", "timeout", "tar"):
        if not info["tools"][name]:
            raise FileNotFoundError(name)
    if not info["tools"]["godot"]["version"].startswith("4.7."):
        raise ValueError("Godot 4.7 required")
    if info["capabilities"]["linux_mapping"]:
        raise ValueError("review Linux integration coverage before skipping")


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
        cmd = ["timeout", str(seconds), *args]
        checks[name]["command"] = cmd

        def execute():
            with log.open("wb") as out:
                code = subprocess.call(cmd, stdout=out, stderr=subprocess.STDOUT, cwd=build)
            checks[name].update(exit=code, log_sha256=digest(log))
            check_output(code, log.read_text(errors="replace"), marker, engine)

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
        inputs = {}
        for depfile in build.glob("*.d"):
            deps = depfile.read_text().replace(chr(92) + "\n", " ").split(":", 1)[1]
            for name in shlex.split(deps):
                if name in inputs:
                    continue
                path = (build / name).resolve()
                inputs[name] = digest(path)
                if path.is_relative_to(work):
                    rel = path.relative_to(work).as_posix()
                    if inputs[name] != info["files"].get(rel):
                        raise ValueError(f"unexpected local input {name}")
                elif not path.is_relative_to("/usr"):
                    raise ValueError(f"review external compiler input {path}")
        if len(list(build.glob("*.d"))) != len(units) + 2 or not inputs:
            raise ValueError("missing compiler dependency records")
        record["compiler_inputs"] = inputs

    def pcm():
        with wave.open(str(build / "demo.wav"), "rb") as wav:
            if wav.getparams()[:4] != (2, 2, 48000, 240000):
                raise ValueError("unexpected WAV format or length")
            data = wav.readframes(240000)
            if len(data) != 960000 or not any(data):
                raise ValueError("truncated or silent WAV")

    save()
    step("preflight", inspect, "clean verified revision and required tools")
    step("snapshot", snapshot, "exact native and godot manifests")
    flags = ["g++", "-std=c++17", "-g", "-fPIC", "-I../native/include", "-MD"]
    units = ["harmony", "sample_data", "synth_engine", "wav_recorder"]
    run("compile", flags + ["-c"] + [f"../native/src/{s}.cpp" for s in units])
    run("archive", ["ar", "rcs", "core.a"] + [s + ".o" for s in units])
    run("link-tests", flags + ["../native/tests/core_tests.cpp", "core.a", "-o", "core_tests"])
    run("native", ["./core_tests"], marker="All chord_lover core tests passed.")
    run("link-demo", flags + ["../native/tools/render_demo.cpp", "core.a", "-o", "render_demo"])
    step("inputs", compiler_inputs, "six depfiles, verified local inputs and hashed system headers")
    run("render", ["./render_demo", "demo.wav"], 60)
    step("wav", pcm, "240000 non-silent stereo frames, 48 kHz PCM16")
    godot = ["godot", "--headless", "--path", str(work / "godot")]
    run("import", godot + ["--editor", "--import"], 90, engine=True)
    for suite, label in SUITES.items():
        run(suite, godot + ["--script", f"res://tests/{suite}_test.gd"], 90,
            f"Chord Lover {label} passed.", True)
    def collect():
        record["artifacts"] = manifest(build)
        record["generated"] = manifest(work / "godot" / ".godot")

    step("artifacts", collect, "SHA-256 manifests")
    print("SKIPPED smoke and recordings (no Linux mapping)\nPASS Linux subset")


if __name__ == "__main__":
    work = Path(tempfile.mkdtemp(prefix="chord-audit.", dir="/tmp"))
    print(work / "run.json", flush=True)
    for key in ("HOME", "TMPDIR", "TMP", "TEMP", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "XDG_DATA_HOME"):
        (work / key).mkdir()
        os.environ[key] = str(work / key)
    for key in ("CPATH", "CPLUS_INCLUDE_PATH", "LIBRARY_PATH", "GCC_EXEC_PREFIX", "COMPILER_PATH"):
        os.environ.pop(key, None)
    signal.signal(signal.SIGTERM, signal.default_int_handler)
    audit(work)
