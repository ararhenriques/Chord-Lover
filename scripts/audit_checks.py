"""Evidence checks for the reviewed Linux x86_64 lane."""
import hashlib
import io
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import wave

from provenance import digest, manifest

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
COUNTS = {"gesture": 202, "sound_designer": 83}
FLAGS = ["-std=c++17", "-g", "-fPIC", "-I../native/include"]
CORE = ("harmony", "sample_data", "synth_engine", "wav_recorder")
RULES = {name + ".d": (name + ".o", f"../native/src/{name}.cpp") for name in CORE}
RULES.update({"core_tests.d": ("core_tests", "../native/tests/core_tests.cpp"),
              "render_demo.d": ("render_demo", "../native/tools/render_demo.cpp")})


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


def verify_rules(build, info):
    if {p.name for p in build.glob("*.d")} != RULES.keys():
        raise ValueError("missing or unexpected dependency records")
    compiler = tool(info, "g++")
    inputs = {"local": {}, "system": {}, "generated": {}}
    records = {}
    for filename, (target, source) in RULES.items():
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
        if raw != subprocess.check_output(cmd, cwd=build, timeout=30, text=True):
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


def check_retained(record, build):
    artifacts = record["artifacts"]
    expected = {"demo.wav": record["checks"]["wav"]["sha256"], PREVIEW: PNG_SHA256}
    for name, item in record["checks"].items():
        if "command" in item:
            expected[name + ".log"] = item["log_sha256"]
    for filename, rule in record["rules"].items():
        expected[filename] = rule["sha256"]
        expected[rule["target"]] = rule["output_sha256"]
    for name, value in expected.items():
        if artifacts.get(name) != value or digest(regular(build / name)) != value:
            raise ValueError(f"artifact mismatch {name}")
    for name, value in IMPORTS.items():
        if record["generated"].get(name) != value:
            raise ValueError(f"import mismatch {name}")
    if manifest(build) != artifacts:
        raise ValueError("changed build artifacts")
    if manifest(build.parent / "godot/.godot") != record["generated"]:
        raise ValueError("changed Godot artifacts")
