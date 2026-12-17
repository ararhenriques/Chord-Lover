"""Evidence checks for the reviewed Linux x86_64 lane."""
from contextlib import contextmanager
import ctypes
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import signal
import subprocess
import tempfile
import time
import wave

from provenance import PINS, ROOT, TOOL_NAMES, digest, git, inventory, manifest, source

# Changes to the compiler or engine need a reviewed replay of the fixtures.
TOOL_HASHES = {
    "g++": "6b3696e4dcb85e1c949c732a02befa50e3983ecf94ce7e8e58d9d503b954b79d",
    "godot": "8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e",
}
ENGINE = "4.7.2.stable.official.ed1daf0bf"
IMPORTS = {
    "global_script_class_cache.cfg": "78e42b5713f1d357c266412211683e2459bcf601fc6455338c1fb2caba181af0",
    "imported/icon.svg-56083ea2a1f1a4f1e49773bdc6d7826c.ctex":
        "640ec83380a279386fad4abcc4e0110d09e6bed81770d0cea5e05c1599c2a14a",
    "imported/save.svg-f4a24f3d3e56e78e8220dbcb3bab9b92.ctex":
        "6e8a31c225f88a279ff05573d0a57db538ebe91b464680950d879910d7dc24e9",
}
PREVIEW = "app-icon-preview.png"
PNG_SHA256 = "132310d5fb20b949e7c90e61fca38999f2164a4c10b5ee9375aa621b9479608b"
SUITES = {"gesture": "gesture tests", "icon": "app icon test", "sound_designer": "sound designer tests"}
COUNTS = {"gesture": 202, "sound_designer": 87}
FLAGS = ["-std=c++17", "-g", "-fPIC", "-I../native/include"]
CORE = ("harmony", "sample_data", "synth_engine", "wav_recorder")
RULES = {name + ".d": (name + ".o", f"../native/src/{name}.cpp") for name in CORE}
RULES.update({"core_tests.d": ("core_tests", "../native/tests/core_tests.cpp"),
              "render_demo.d": ("render_demo", "../native/tools/render_demo.cpp")})


# Acceptance is fixed independently of the runner's dispatch loop.
REQUIRED_CHECKS = ("preflight", "snapshot", "compile", "archive", "link-tests", "native",
        "link-demo", "inputs", "render", "wav", "import", "gesture", "icon", "sound_designer",
        "artifacts", "smoke", "recordings")
BUILD_STEPS = ("compile", "archive", "link-tests", "link-demo")
UNITS = {"compile": tuple(s + ".d" for s in CORE),
         "link-tests": ("core_tests.d",), "link-demo": ("render_demo.d",)}
CONSUMES = {"archive": tuple(s + ".o" for s in CORE), "link-tests": ("core.a",),
            "link-demo": ("core.a",), "native": ("core_tests",), "render": ("render_demo",)}
PRODUCTS = {step: tuple(path for dep in deps for path in (dep, RULES[dep][0]))
            for step, deps in UNITS.items()}
PRODUCTS.update({"archive": ("core.a",), "render": ("demo.wav",), "icon": (PREVIEW,)})
MARKERS = {"native": "All chord_lover core tests passed.",
           "render": "Rendered C major 1-5-6-4 progression to demo.wav",
           **{name: f"Chord Lover {label} passed." for name, label in SUITES.items()}}
INTERNAL = {"preflight": "clean verified revision and required tools",
            "snapshot": "exact native and godot manifests",
            "inputs": "compiler inputs and reproducible outputs match the producing steps",
            "wav": "240000 non-silent stereo frames, 48 kHz PCM16",
            "artifacts": "validated WAV, logs, inputs and retained SHA-256 manifests"}
SKIP = dict(status="SKIPPED", reason="no Linux mapping", expected="Windows integration")


MISSING_LANES = ("Windows", "Android build/export/device", "human listening", "iOS",
                 "Release and sanitizers")
LIMITATIONS = "Linux subset only. No extension loaded or behavioral baseline."

COMPILER_OVERRIDES = ("CPATH", "CPLUS_INCLUDE_PATH", "LIBRARY_PATH", "GCC_EXEC_PREFIX", "COMPILER_PATH",
                "CFLAGS", "CXXFLAGS", "CPPFLAGS", "LDFLAGS", "DEPENDENCIES_OUTPUT",
                "SUNPRO_DEPENDENCIES", "GCC_COMPARE_DEBUG", "GCC_EXTRA_DIAGNOSTIC_OUTPUT")


@contextmanager
def process_group(cmd, **options):
    # Linux PR_SET_CHILD_SUBREAPER. GNU timeout can itself die from the
    # group KILL, leaving grandchildren to an init that never reaps them.
    if ctypes.CDLL(None).prctl(36, 1, 0, 0, 0):
        raise OSError("cannot supervise process group")
    proc = subprocess.Popen(cmd, start_new_session=True, **options)
    try:
        yield proc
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


def supervised(cmd, build, log, *, env=None):
    with log.open("xb") as out, process_group(cmd, stdout=out, stderr=subprocess.STDOUT,
                                             cwd=build, env=env) as proc:
        return proc.wait()


def command(name, build, info):
    flags = ["g++", *FLAGS, f"-fdebug-prefix-map={build}=.", "-MD"]
    godot = ["godot", "--headless", "--path", "../godot"]
    args = {
        "compile": flags + ["-c", *(RULES[d][1] for d in UNITS["compile"])],
        "archive": ["ar", "rcsD", "core.a", *CONSUMES["archive"]],
        "link-tests": flags + [RULES["core_tests.d"][1], "core.a", "-o", "core_tests"],
        "native": ["./core_tests"],
        "link-demo": flags + [RULES["render_demo.d"][1], "core.a", "-o", "render_demo"],
        "render": ["./render_demo", "demo.wav"],
        "import": godot + ["--editor", "--import"],
        **{s: godot + ["--verbose", "--script", f"res://tests/{s}_test.gd"] for s in SUITES},
    }[name]
    seconds = 90 if args[0] == "godot" else 60 if name == "render" else 120
    executable = args[0] if args[0].startswith("./") else tool(info, args[0])
    return [tool(info, "timeout"), "--kill-after=2s", str(seconds), executable, *args[1:]]


def expectation(name):
    if name in INTERNAL:
        return INTERNAL[name]
    engine = name == "import" or name in SUITES
    return ("exit 0" + (" without unexpected errors" if engine else "")
            + (" and " + MARKERS[name] if name in MARKERS else ""))


EXT = "res://addons/chord_lover/chord_lover.gdextension"
KNOWN = {
    f"ERROR: Error loading extension: '{EXT}'.",
    f"ERROR: GDExtension dynamic library not found: '{EXT}'.",
    "ERROR: No GDExtension library found for current OS and architecture "
    f"(linux.x86_64) in configuration file: {EXT}",
}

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
    definition = ROOT / "godot/addons/chord_lover/chord_lover.gdextension"
    mapping = [line for line in definition.read_text().splitlines() if "res://" in line]
    if info["mapping"] != mapping or any(line.strip().startswith("linux.") for line in mapping):
        raise ValueError("Linux mapping does not support the recorded skips")
    if info["capabilities"]["linux_mapping"]:
        raise ValueError("review Linux integration coverage before skipping")


def tool(info, name):
    saved = info["tools"][name]
    path = Path(shutil.which(name) or "").resolve()
    if (str(path) != saved["path"] or digest(path) != saved["sha256"]
            or saved["sha256"] != TOOL_HASHES.get(name, saved["sha256"])):
        raise ValueError(f"unverified tool {name}")
    return str(path)


def regular(path):
    if path.is_symlink() or not path.is_file() or path.stat().st_nlink != 1:
        raise ValueError(f"missing or linked evidence {path}")
    return path


def read_rules(build, info, filenames):
    compiler = tool(info, "g++")
    inputs = {"local": {}, "system": {}, "generated": {}}
    records = {}
    env = {k: v for k, v in os.environ.items() if k not in COMPILER_OVERRIDES}
    for filename in filenames:
        target, source = RULES[filename]
        raw = regular(build / filename).read_text()
        lines = raw.replace(chr(92) + "\n", " ").splitlines()
        if len(lines) != 1 or not lines[0].startswith(target + ": "):
            raise ValueError(f"invalid target or rule count in {filename}")
        names = shlex.split(lines[0].split(":", 1)[1])
        if not names or names[0] != source or len(names) != len(set(names)):
            raise ValueError(f"wrong primary source or duplicate input in {filename}")
        # Recompute under the reviewed flags. A plausible first line alone
        # cannot detect a missing header or an injected -include.
        cmd = [compiler, *FLAGS, "-M", "-MT", target, source]
        with process_group(cmd, cwd=build, env=env, stdout=subprocess.PIPE, text=True) as proc:
            output, _ = proc.communicate(timeout=30)
            if proc.returncode:
                raise subprocess.CalledProcessError(proc.returncode, cmd)
        if raw != output:
            raise ValueError(f"dependency replay mismatch in {filename}")
        for name in names:
            path = (build / name).resolve(strict=True)
            if path.is_relative_to(build.parent):
                rel = path.relative_to(build.parent).as_posix()
                if digest(regular(path)) != info["files"].get(rel):
                    raise ValueError(f"unexpected local input {name}")
                group = "local"
            elif any(path.is_relative_to(root) for root in ("/usr/include", "/usr/lib/gcc", "/usr/lib/linux/uapi")):
                group = "system"
            else:
                raise ValueError(f"unexpected compiler input {path}")
            if name not in inputs[group]:
                inputs[group][name] = digest(path)
        records[filename] = dict(target=target, source=source, inputs=names, replay=cmd,
                                 sha256=digest(build / filename), output_sha256=digest(regular(build / target)))
    return inputs, records


def hashes(build, names):
    return {name: digest(regular(build / name)) for name in names}


def verify_rules(build, info):
    if {p.name for p in build.glob("*.d")} != RULES.keys():
        raise ValueError("missing or unexpected dependency records")
    inputs, rules = read_rules(build, info, RULES)
    # Rebuild only from the verified native snapshot. Never use a retained
    # object, archive, executable, or command line as a replay input.
    with tempfile.TemporaryDirectory(prefix="chord-rebuild.", dir="/tmp") as temp:
        replay = Path(temp) / "build"
        replay.mkdir()
        native = Path(temp) / "native"
        shutil.copytree(build.parent / "native", native, symlinks=True)
        if manifest(native) != snapshot_files(info, "native"):
            raise ValueError("changed native snapshot")
        env = {k: v for k, v in os.environ.items() if k not in COMPILER_OVERRIDES}
        env.update(TMPDIR=temp, TMP=temp, TEMP=temp)
        for step in BUILD_STEPS:
            log = replay / (step + ".log")
            code = supervised(command(step, replay, info), replay, log, env=env)
            if code:
                raise ValueError(f"rebuild {step} exit {code}: {log.read_text(errors='replace')[-2000:]}")
            if hashes(replay, PRODUCTS[step]) != hashes(build, PRODUCTS[step]):
                raise ValueError(f"independent rebuild mismatch at {step}")
    return inputs, rules


def snapshot_files(info, folder):
    prefix = folder + "/"
    return {k[len(prefix):]: v for k, v in info["files"].items() if k.startswith(prefix)}


def check_engine(name, output, work, info):
    lines = re.sub(r"\x1b\[[0-9;]*m", "", output).splitlines()
    required = [f"Godot Engine v{ENGINE} - https://godotengine.org"]
    if name == "import":
        required += ["[ DONE ] update_scripts_classes", "[ DONE ] reimport", "[ DONE ] loading_editor_layout"]
        for rel, expected in IMPORTS.items():
            if digest(regular(work / "godot/.godot" / rel)) != expected:
                raise ValueError(f"unexpected import {rel}")
    else:
        script = f"tests/{name}_test.gd"
        if digest(regular(work / "godot" / script)) != info["files"]["godot/" + script]:
            raise ValueError(f"changed script {script}")
        uri = "res://" + script
        required.append(f"Completed load for: '{uri}' remapped '{uri}' at thread -1")
        if name == "icon":
            if digest(regular(work / "build" / PREVIEW)) != PNG_SHA256:
                raise ValueError("unexpected icon preview")
            required.append("Completed load for: 'res://assets/icon.svg' remapped 'res://assets/icon.svg' at thread -1")
        else:
            required.append(f"{name} checks run: {COUNTS[name]}")
        required += [f"Chord Lover {SUITES[name]} passed.", 'XR: Removed interface "OpenXR"']
    pos = 0
    for evidence in required:
        if evidence not in lines[pos:]:
            raise ValueError(f"missing or out of order: {evidence}")
        pos = lines.index(evidence, pos) + 1


def pcm(path):
    raw = regular(path).read_bytes()
    with wave.open(io.BytesIO(raw), "rb") as wav:
        if wav.getparams()[:4] != (2, 2, 48000, 240000):
            raise ValueError("unexpected WAV format or length")
        data = wav.readframes(240001)
        if len(data) != 960000 or not any(data):
            raise ValueError("truncated or silent WAV")
    return hashlib.sha256(raw).hexdigest()


def read_record(path):
    def unique(pairs):
        result = {}
        for key, value in pairs:
            if key in result:
                raise ValueError(f"duplicate evidence key {key}")
            result[key] = value
        return result
    return json.loads(regular(path).read_text(), object_pairs_hook=unique)


def validate_log(name, code, output, build, info):
    engine = name == "import" or name in SUITES
    check_output(code, output, MARKERS.get(name), engine)
    if engine:
        check_engine(name, output, build.parent, info)


def check_preflight(record, original):
    info = record["environment"]
    if info.get("pins") != PINS:
        raise ValueError("missing or unapproved preflight dependency pins")
    if record.get("missing") != list(MISSING_LANES) or record.get("limitations") != LIMITATIONS:
        raise ValueError("incomplete or changed verification coverage")
    if set(info.get("tools", {})) != set(TOOL_NAMES):
        raise ValueError("incomplete preflight tool inventory")
    caps = info.get("capabilities")
    expected = dict(native_probe=True, render_probe=True, script_probe=True,
                    adb_probe=info["tools"]["adb"] is not None, linux_mapping=False)
    if not isinstance(caps, dict) or caps.keys() != expected.keys() or any(
            caps[key] is not value for key, value in expected.items()):
        raise ValueError("incomplete or contradictory preflight capabilities")
    if (info.get("profile") != str(original.parent / "HOME") or
            info.get("temp") != str(original.parent / "TMPDIR") or
            type(info.get("uid")) is not int or info["uid"] <= 0 or
            type(info.get("free_bytes")) is not int or info["free_bytes"] <= 0):
        raise ValueError("invalid rootless audit profile")
    # Reprobe tool identities (including optional tools) and the checkout mapping.
    # HOME, TMPDIR and free space describe the original private run.
    live = {}
    inventory(live)
    for key in ("system", "arch", "tools", "mapping", "extensions"):
        if info.get(key) != live[key]:
            raise ValueError(f"preflight inventory mismatch: {key}")
    require(info)
    if info["arch"] != "x86_64" or not info["system"].startswith("Linux"):
        raise ValueError("wrong audit profile")


def check_retained(record, build):
    checks = record["checks"]
    info = record["environment"]
    if record.get("state") != "complete" or tuple(checks) != REQUIRED_CHECKS:
        raise ValueError("incomplete audit or unexpected checks")
    original = Path(record["build_directory"])
    if not original.is_absolute() or original.name != "build":
        raise ValueError("invalid execution directory")
    check_preflight(record, original)
    artifacts = record["artifacts"]
    expected = {}
    for name in REQUIRED_CHECKS:
        item = checks[name]
        if name in ("smoke", "recordings"):
            if item != SKIP or info["capabilities"]["linux_mapping"] is not False:
                raise ValueError(f"invalid skip {name}")
            continue
        row = dict(status="PASS", reason="matched", expected=expectation(name))
        if name == "wav":
            row["sha256"] = pcm(build / "demo.wav")
            if row["sha256"] != expected["demo.wav"]:
                raise ValueError("WAV changed since render")
        if name not in INTERNAL:
            log = name + ".log"
            row["command"] = command(name, original, info)
            row["exit"] = 0
            if type(item.get("exit")) is not int or item["exit"] != 0:
                raise ValueError(f"missing or unsuccessful exit for {name}")
            row["log_sha256"] = digest(regular(build / log))
            expected[log] = row["log_sha256"]
            if name in CONSUMES:
                row["consumed"] = {key: expected[key] for key in CONSUMES[name]}
            if name in PRODUCTS:
                row["produced"] = hashes(build, PRODUCTS[name])
                expected.update(row["produced"])
            validate_log(name, item["exit"], (build / log).read_text(errors="replace"), build, info)
        if item != row:
            raise ValueError(f"invalid execution record for {name}")
    if expected != artifacts or manifest(build) != artifacts:
        raise ValueError("unexpected, missing or changed build artifacts")
    if artifacts[PREVIEW] != PNG_SHA256:
        raise ValueError("unexpected preview")

    identity = {}
    target = info["target"].removeprefix("refs/heads/")
    source(identity, target=os.getenv("CHORD_TARGET", target),
           candidate=os.getenv("CHORD_CANDIDATE", git(ROOT, "rev-parse", "HEAD")),
           base=os.getenv("CHORD_BASE", info["fetched"]))
    if info["candidate"] != info["head"] and not (info["candidate"] is None and info["head"] == info["fetched"]):
        raise ValueError("contradictory preflight candidate")
    for key in ("repository", "target", "fetched", "advertised", "branch", "head", "tree", "files",
                "manifest_sha256", "changes"):
        if identity[key] != info[key]:
            raise ValueError(f"source evidence mismatch: {key}")

    generated = manifest(build.parent / "godot/.godot")
    if generated != record["generated"]:
        raise ValueError("changed Godot artifacts")
    for folder in ("native", "godot"):
        files = snapshot_files(info, folder)
        if folder == "godot":
            files.update({".godot/" + k: v for k, v in generated.items()})
        if manifest(build.parent / folder) != files:
            raise ValueError(f"changed snapshot {folder}")
    inputs, rules = verify_rules(build, info)
    if inputs != record["compiler_inputs"] or rules != record["rules"]:
        raise ValueError("compiler evidence differs from the producing steps")


def read_audit(path):
    if path.name != "run.json":
        raise ValueError("expected published run.json")
    path = path.parent.resolve() / path.name
    record = read_record(path)
    if regular(path.with_name("run.sha256")).read_text() != digest(path) + "\n":
        raise ValueError("audit receipt mismatch")
    check_retained(record, path.parent / "build")
    return record


if __name__ == "__main__":
    import sys
    signal.signal(signal.SIGTERM, signal.default_int_handler)
    try:
        checked = read_audit(Path(sys.argv[1]))
    except KeyboardInterrupt:
        sys.exit("Independent verification interrupted")
    print("Verified Linux subset", checked["id"], checked["environment"]["head"])
