"""CMake dependency preparation and generated binding verification."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from provenance import PINS, dependency, manifest

URLS = {"godot-cpp": "https://github.com/godotengine/godot-cpp.git",
        "oboe": "https://github.com/google/oboe.git"}


def fresh(path):
    if os.path.lexists(path):
        raise ValueError(f"existing output {path}, use a fresh build")


def populate(name, source):
    # Only called for an absent default destination, never for an override.
    source.mkdir(parents=True)
    for args in (["init", "-q"], ["remote", "add", "origin", URLS[name]],
                 ["fetch", "--depth=1", "origin", PINS[name]],
                 ["checkout", "-q", "--detach", PINS[name]]):
        subprocess.run(["git", "-C", source, *args], check=True, stdout=sys.stderr)


def prepare(build, extension, offline, sources):
    if (extension.resolve() != extension or ".." in extension.parts or
            (extension.exists() and (not extension.is_dir() or any(extension.iterdir())))):
        raise ValueError(f"unsafe or occupied extension output {extension}")
    if build.resolve(strict=True) != build or not build.is_dir():
        raise ValueError("unsafe build root")
    if os.name == "posix" and (build.stat().st_uid != os.getuid() or build.stat().st_mode & 0o022):
        raise ValueError("use a private build root")
    deps = build / "_deps"
    if deps.resolve() != deps:
        raise ValueError("unsafe dependency directory")
    for name, source in sources.items():
        fresh(build / (name + "-inputs.json"))
        fresh(deps / (name + "-build"))
        if not source.is_absolute() or source.resolve() != source:
            raise ValueError(f"unsafe dependency path {source}")
    stage = Path(tempfile.mkdtemp(prefix=".verification-", dir=build))
    try:
        for key, source in sources.items():
            name = key.replace("_", "-")
            if not offline and not os.path.lexists(source) and source == deps / (key + "-src"):
                populate(name, source)
            result = {}
            dependency(name, source, PINS[name], result)
            (stage / (key + "-inputs.json")).write_text(json.dumps(result, indent=2) + "\n")
    except Exception as exc:
        (stage / "failure.txt").write_text(str(exc))
        print(f"Private failed verification at {stage}", file=sys.stderr)
        raise
    return stage


def publish(stage):
    # link() atomically refuses even a dangling symlink or a late regular file.
    reports = list(stage.glob("*-inputs.json"))
    for report in reports:
        fresh(stage.parent / report.name)
    for report in reports:
        os.link(report, stage.parent / report.name)
        report.unlink()
    stage.rmdir()


def bindings(source, binary):
    dependency("godot-cpp", source, PINS["godot-cpp"], {})
    with tempfile.TemporaryDirectory(dir=binary) as clean:
        subprocess.run([sys.executable, "-B", "-c",
                        "from binding_generator import generate_bindings; "
                        "import sys; generate_bindings('gdextension/extension_api.json', "
                        "'True', '64', 'single', sys.argv[1])", clean], cwd=source, check=True)
        if manifest(binary / "gen") != manifest(Path(clean) / "gen"):
            raise ValueError("generated bindings differ from clean pinned generation")


if __name__ == "__main__":
    action, *args = sys.argv[1:]
    if action == "prepare":
        build, extension, offline, *paths = args
        sources = dict(zip(("godot_cpp", "oboe"), map(Path, paths)))
        print(prepare(Path(build), Path(extension), offline == "offline", sources))
    elif action == "publish":
        publish(Path(*args))
    elif action == "generator":
        dependency("godot-cpp", Path(*args), PINS["godot-cpp"], {})
    elif action == "bindings":
        bindings(*map(Path, args))
    else:
        raise ValueError(action)
