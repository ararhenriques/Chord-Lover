"""Read-only source and dependency checks. No fetch or checkout."""
import hashlib
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
REPO = "https://github.com/ararhenriques/Chord-Lover.git"
PINS = {"godot-cpp": "60b5a4196de8442b43b32ba68ebe1e79cfcb762f",
        "oboe": "a81bb9f87d4105b84b682685d3bfbb5beca371d1"}


PIN_MANIFESTS = {
    "godot-cpp": "7816948d6a13fbc336243fd32cb7cd5cf5bf40f5295332229934530d3790cdea",
    "oboe": "5e6e6a9d7a0d49b9d8fdf405251e3af7da27d5bada570455428971cbab015357",
}


def git(root, *args):
    return subprocess.check_output(
        ["git", "--no-optional-locks", "--no-replace-objects", "-c", "core.commitGraph=false", "-C", root, *args],
        timeout=45).decode().rstrip("\n")


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def manifest(root):
    if root.is_symlink() or not root.is_dir():
        raise ValueError(f"unsafe root {root}")
    files = {}
    for path in root.iterdir():
        if path == root / ".git":
            continue
        for item in [path, *path.rglob("*")]:
            if item.is_symlink() or not (item.is_dir() or item.is_file()):
                raise ValueError(f"unsupported input {item}")
            if item.is_file():
                if item.stat().st_nlink != 1:
                    raise ValueError(f"linked input {item}")
                files[item.relative_to(root).as_posix()] = digest(item)
    return files


def check_repository(root):
    overrides = {"GIT_DIR", "GIT_COMMON_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE",
                 "GIT_OBJECT_DIRECTORY", "GIT_ALTERNATE_OBJECT_DIRECTORIES",
                 "GIT_REPLACE_REF_BASE", "GIT_GRAFT_FILE", "GIT_SHALLOW_FILE",
                 "GIT_NAMESPACE", "GIT_EXEC_PATH", "GIT_QUARANTINE_PATH"}
    for key in os.environ:
        if key in overrides or key.startswith("GIT_CONFIG"):
            raise ValueError(f"repository override {key}")
    common = Path(git(root, "rev-parse", "--path-format=absolute", "--git-common-dir"))
    for name in ("info/grafts", "objects/info/alternates", "objects/info/http-alternates"):
        if os.path.lexists(common / name):
            raise ValueError(f"untrusted Git metadata {name}")
    if git(root, "for-each-ref", "--format=%(refname)", "refs/replace/"):
        raise ValueError("replacement refs")
    for key in git(root, "config", "--name-only", "--list").lower().splitlines():
        if key in ("core.worktree", "core.alternaterefscommand", "remote.origin.uploadpack",
                   "remote.origin.vcs", "extensions.partialclone") or key.endswith(".insteadof"):
            raise ValueError(f"repository override {key}")


def verify(root, pin, info, advertised=None):
    check_repository(root)
    if Path(git(root, "rev-parse", "--show-toplevel")).resolve() != root.resolve():
        raise ValueError("foreign destination")
    head = git(root, "rev-parse", "HEAD")
    info.update(head=head, tree=git(root, "rev-parse", "HEAD^{tree}"),
                changes=git(root, "status", "--porcelain", "--ignored", "-uall").splitlines())
    if head != pin or (advertised is not None and advertised != pin):
        raise ValueError("stale checkout or moved ref")
    if info["changes"]:
        raise ValueError(f"dirty inputs: {info['changes'][:3]}")
    # Compare raw bytes even when Git's index flags hide edits or filters.
    expected = {}
    for row in git(root, "ls-tree", "-rz", head).split("\0")[:-1]:
        meta, name = row.split("\t", 1)
        mode, kind, oid = meta.split()
        if kind != "blob" or mode not in ("100644", "100755"):
            raise ValueError(f"unsupported tree entry {name}")
        expected[name] = oid
    files = manifest(root)
    if files.keys() != expected.keys():
        raise ValueError("unexpected or missing files")
    for name, oid in expected.items():
        data = (root / name).read_bytes()
        if hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest() != oid:
            raise ValueError(f"modified bytes: {name}")
    info["files"] = dict(sorted(files.items()))
    info["manifest_sha256"] = hashlib.sha256(json.dumps(info["files"]).encode()).hexdigest()


TOOL_NAMES = ("git", "g++", "ar", "python3", "godot", "timeout", "tar", "cmake", "ninja", "adb")


def inventory(info):
    info.update(system=platform.platform(), arch=platform.machine(),
                profile=str(Path.home()), temp=os.getenv("TMPDIR", "/tmp"),
                pins=PINS.copy(), tools={})
    for tool in TOOL_NAMES:
        path = shutil.which(tool)
        info["tools"][tool] = None
        if path:
            try:
                output = subprocess.check_output([path, "--version"], stderr=subprocess.STDOUT,
                                                 timeout=15).decode()
            except (OSError, subprocess.SubprocessError):
                continue
            info["tools"][tool] = dict(path=os.path.realpath(path), version=output.splitlines()[0],
                                       sha256=digest(path))
    mapping = ROOT / "godot/addons/chord_lover/chord_lover.gdextension"
    info["mapping"] = [s for s in mapping.read_text().splitlines() if "res://" in s]
    info["extensions"] = manifest(mapping.parent / "bin") if (mapping.parent / "bin").exists() else {}
    tools = info["tools"]
    native = bool(tools["g++"] and tools["ar"])
    info["capabilities"] = dict(native_probe=native, render_probe=native,
                                script_probe=bool(tools["godot"]), adb_probe=bool(tools["adb"]),
                                linux_mapping=any(s.startswith("linux.") for s in info["mapping"]))


def source(info, root=ROOT, repo=REPO, target="main", candidate=None, base=None):
    check_repository(root)
    if git(root, "rev-parse", "--is-shallow-repository") != "false":
        raise ValueError("incomplete candidate history")
    ref = "refs/heads/" + target
    git(root, "check-ref-format", ref)
    if git(root, "remote", "get-url", "--all", "origin") != repo:
        raise ValueError("unexpected origin")
    fetched = git(root, "rev-parse", "--verify", f"refs/remotes/origin/{target}^{{commit}}")
    remote, name = git(root, "ls-remote", "--exit-code", "origin", ref).split()
    info.update(repository=repo, target=ref, advertised=remote, fetched=fetched,
                candidate=candidate, branch=git(root, "branch", "--show-current"))
    verify(root, candidate or fetched, info)
    if base is not None and base != fetched:
        raise ValueError("unexpected target base")
    if ref != name or fetched != remote:
        raise ValueError("stale tracking ref")
    git(root, "merge-base", "--is-ancestor", fetched, info["head"])


def preflight(info):
    inventory(info)
    source(info, target=os.getenv("CHORD_TARGET", "main"), candidate=os.getenv("CHORD_CANDIDATE"),
           base=os.getenv("CHORD_BASE"))


def dependency(name, directory, pin, result):
    if pin != PINS[name]:
        raise ValueError("unapproved pin")
    verify(Path(directory), pin, result)
    if result["manifest_sha256"] != PIN_MANIFESTS[name]:
        raise ValueError("dependency manifest mismatch")


if __name__ == "__main__":
    result = {}
    try:
        if len(sys.argv) == 1:
            preflight(result)
        else:
            _, name, directory, pin = sys.argv
            dependency(name, directory, pin, result)
    finally:
        print(json.dumps(result, indent=2))
