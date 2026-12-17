"""Linux Ninja replay. Supply verified godot-cpp and Oboe source directories."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import tempfile

from provenance import ROOT as CHECKOUT, PINS, dependency, digest, git, manifest, verify

OBJECTS = ("godot_extension/CMakeFiles/chord_lover_godot.dir/src/register_types.cpp.o",
           "_deps/godot_cpp-build/CMakeFiles/godot-cpp.dir/gen/src/classes/audio_stream.cpp.o")
GEN = "_deps/godot_cpp-build/gen"
KEEP = b"review-keep\n"


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def command(*args, reject=None, env=None):
    result = subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            text=True, env=env, timeout=180)
    with (work / "commands.log").open("a") as log:
        print(args, result.returncode, result.stdout, file=log)
    if reject:
        require(result.returncode and reject in result.stdout, result.stdout)
    else:
        require(result.returncode == 0, result.stdout)
    return result.stdout


def configure(build, *flags, **kwargs):
    return command("cmake", "-S", ROOT, "-B", build, "-G", "Ninja", *flags, **kwargs)


def sentinels():
    for name in ("godot_cpp", "oboe"):
        for kind in ("symlink", "hardlink", "regular", "directory", "foreign-source"):
            build = work / f"{name}-{kind}"
            sentinel = build / "_deps" / (name + "-src") / "keep"
            sentinel.parent.mkdir(parents=True)
            sentinel.write_bytes(KEEP)
            report = build / (name + "-inputs.json")
            if kind == "symlink":
                report.symlink_to(sentinel.relative_to(build))
            elif kind == "hardlink":
                os.link(sentinel, report)
            elif kind == "regular":
                report.write_bytes(KEEP)
            elif kind == "directory":
                report.mkdir()
            flags = [] if name == "godot_cpp" else ["-DANDROID=ON", overrides[0]]
            before = digest(sentinel)
            configure(build, *flags, reject="existing output" if kind != "foreign-source" else "not a git repository")
            require(sentinel.read_bytes() == KEEP and before == digest(sentinel), "changed sentinel")
            if kind in ("symlink", "hardlink", "regular"):
                require(report.read_bytes() == KEEP and digest(report) == before, "changed report")
            if name == "oboe":
                require(not (build / "godot_cpp-inputs.json").exists(), "partial publication")
            print(name, kind, before, digest(sentinel))
    unsafe = work / "unsafe"
    unsafe.mkdir()
    (unsafe / "_deps").symlink_to(work)
    configure(unsafe, reject="unsafe dependency directory")


def smudge():
    home = work / "filter"
    home.mkdir()
    env = dict(os.environ, HOME=str(home), XDG_CONFIG_HOME=str(home))
    (home / "attributes").write_text("CMakeLists.txt filter=review\n")
    script = home / "smudge.sh"
    script.write_text("""cat
if [ "$1" = CMakeLists.txt ]; then
    echo 'message(STATUS "REVIEW_EVALUATED")'
fi
""")
    command("git", "config", "--global", "core.attributesFile", home / "attributes", env=env)
    command("git", "config", "--global", "filter.review.smudge", f"bash {script} %f", env=env)
    for name, flags in (("godot_cpp", []), ("oboe", ["-DANDROID=ON", overrides[0]])):
        build = work / ("smudge-" + name)
        source = build / "_deps" / (name + "-src")
        for state in ("absent", "cached"):
            failures = set(build.glob(".verification-*/failure.txt"))
            if state == "cached":
                git(source, "update-index", "--assume-unchanged", "CMakeLists.txt")
            log = configure(build, *flags, reject="Private failed verification at", env=env)
            failure, = set(build.glob(".verification-*/failure.txt")) - failures
            reason = failure.read_text()
            require("CMakeLists.txt" in reason and reason.startswith(("dirty inputs:", "modified bytes:")),
                    f"unexpected dependency refusal: {reason}")
            require("REVIEW_EVALUATED" in (source / "CMakeLists.txt").read_text(),
                    "filter injection did not run")
            require("REVIEW_EVALUATED" not in log and not list(build.glob("*-inputs.json"))
                    and not list((build / "_deps").glob("*-build")),
                    "evaluated or published invalid input")
            print("rejected smudged", name, state, reason)


def sample(build, project, pinned):
    configure(build, *overrides, "-DCMAKE_BUILD_TYPE=Debug", "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON")
    command("ninja", "-C", build, "-j2", "-v", *OBJECTS)
    generated = manifest(build / GEN)
    tree = hashlib.sha256("".join(f"{generated[p]}  ./{p}\n" for p in sorted(generated)).encode()).hexdigest()
    cache = (build / "CMakeCache.txt").read_text()
    config = dict(re.findall(r"^((?:GODOTCPP_\w+|CMAKE_(?:BUILD_TYPE|CXX_FLAGS\w*|GENERATOR))):\w+=(.*)$",
                             cache, re.M))
    data = dict(head=project["head"], tree=tree, generated=generated, config=config,
                cache=digest(build / "CMakeCache.txt"), dependency=pinned["manifest_sha256"],
                generator=pinned["files"]["binding_generator.py"],
                api=pinned["files"]["gdextension/extension_api.json"], objects={}, tools={})
    for path in re.findall(r"^(?:_Python3_EXECUTABLE|CMAKE_(?:CXX_COMPILER|MAKE_PROGRAM|COMMAND)):\w+=(.*)$",
                           cache, re.M):
        data["tools"][path] = digest(path)
    data["tools"][shutil.which("ninja")] = digest(shutil.which("ninja"))
    commands = json.loads((build / "compile_commands.json").read_text())
    for obj in OBJECTS:
        entry, = [e for e in commands if e["output"] == obj]
        lines = command("ninja", "-C", build, "-t", "deps", obj).splitlines()
        inputs = [s.strip() for s in lines[1:] if s.strip()]
        require(lines[0].startswith(f"{obj}: #deps {len(inputs)},") and lines[0].endswith("(VALID)")
                and inputs[0] == entry["file"], "invalid dependency record")
        compiler = shlex.split(entry["command"])[0]
        require(compiler in data["tools"], "unknown compiler")
        groups = {k: {} for k in ("generated", "pinned", "project", "system")}
        for name in inputs:
            path = (build / name).resolve(strict=True)
            value = digest(path)
            for group, root, files in (("generated", build / GEN, generated),
                                       ("pinned", args.godot, pinned["files"]),
                                       ("project", ROOT, project["files"])):
                if path.is_relative_to(root):
                    require(files.get(path.relative_to(root).as_posix()) == value, f"drift {path}")
                    break
            else:
                require(path.is_relative_to("/usr"), f"external input {path}")
                group = "system"
            groups[group][name] = value
        require(groups["generated"] and groups["pinned"], "incomplete input evidence")
        data["objects"][obj] = dict(command=entry, inputs=groups, sha256=digest(build / obj))
        print(obj, len(inputs), data["objects"][obj]["sha256"])
    (build / "sample.json").write_text(json.dumps(data, indent=2))
    print("generated", tree)
    return data


def replay():
    project = {}
    verify(ROOT, git(ROOT, "rev-parse", "HEAD"), project)
    print("candidate", project["head"], flush=True)
    sentinels()
    both = work / "selection"
    configure(both, "-DANDROID=ON", "-DANDROID_ABI=arm64-v8a", "-DCMAKE_BUILD_TYPE=Debug", *overrides)
    for name, path in (("oboe", args.oboe), ("godot-cpp", args.godot)):
        pinned = {}
        dependency(name, path, PINS[name], pinned)
        report = both / (name.replace("-", "_") + "-inputs.json")
        require(report.stat().st_nlink == 1 and json.loads(report.read_text()) == pinned, name)
        print(name, pinned["manifest_sha256"])
    # Every real configure gets a fresh project bin. Keep prior directories as evidence.
    bin_dir = ROOT / "godot/addons/chord_lover/bin"
    if bin_dir.exists():
        bin_dir.rename(work / "selection-bin")
    configure(work / "missing", "-DFETCHCONTENT_FULLY_DISCONNECTED=ON", reject="returned non-zero")
    if args.online:
        smudge()
        configure(work / "online")
    first, second = work / "first", work / "second"
    a, b = (sample(build, project, pinned) for build in (first, second))
    for key in ("generated", "config", "tools", "api", "generator"):
        require(a[key] == b[key], f"generation mismatch {key}")
    for obj in OBJECTS:
        for key in ("inputs", "command"):
            left = json.dumps(a["objects"][obj][key], sort_keys=True).replace(str(first), "BUILD")
            right = json.dumps(b["objects"][obj][key], sort_keys=True).replace(str(second), "BUILD")
            require(left == right, f"compiler drift {key}")
    with (second / GEN / "src/classes/audio_stream.cpp").open("a") as out:
        out.write("\nint review_probe() { return 18; }\n")
    command("ninja", "-C", second, OBJECTS[1], reject="generated bindings differ")
    require(digest(second / OBJECTS[1]) == b["objects"][OBJECTS[1]]["sha256"], "object replaced")
    configure(second, *overrides, reject="existing output")
    api = json.loads((args.godot / "gdextension/extension_api.json").read_text())
    api["header"]["version_patch"] = 18
    custom = work / "custom.json"
    custom.write_text(json.dumps(api))
    for build in (first, work / "custom"):
        configure(build, *overrides, f"-DGODOTCPP_CUSTOM_API_FILE={custom}", reject="Unverified binding")
    for name, path in (("oboe", args.oboe), ("godot-cpp", args.godot)):
        dependency(name, path, PINS[name], {})
    for name, source, filename, flag in (
            ("godot_cpp", args.godot, "binding_generator.py", "--skip-worktree"),
            ("oboe", args.oboe, "CMakeLists.txt", "--assume-unchanged")):
        changed = work / ("changed-" + name)
        command("git", "clone", "--no-local", source, changed)
        git(changed, "update-index", flag, filename)
        with (changed / filename).open("a") as stream:
            stream.write("\n# cache drift\n")
        configure(work / ("dirty-" + name), "-DANDROID=ON", *overrides,
                  f"-DFETCHCONTENT_SOURCE_DIR_{name.upper()}={changed}", reject="modified bytes")
    print("PASS Linux binding samples and negative controls")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("godot", type=Path)
    parser.add_argument("oboe", type=Path)
    parser.add_argument("--online", action="store_true", help="also exercise real Git fetch and smudge")
    args = parser.parse_args()
    overrides = [f"-DFETCHCONTENT_SOURCE_DIR_GODOT_CPP={args.godot}",
                 f"-DFETCHCONTENT_SOURCE_DIR_OBOE={args.oboe}", "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"]
    work = Path(tempfile.mkdtemp(prefix="chord-bindings."))
    print(work, flush=True)
    os.environ["PYTHONDONTWRITEBYTECODE"] = "1"
    ROOT = work / "project"
    command("git", "clone", "--no-local", CHECKOUT, ROOT)
    require(git(ROOT, "rev-parse", "HEAD") == git(CHECKOUT, "rev-parse", "HEAD"), "clone mismatch")
    replay()
