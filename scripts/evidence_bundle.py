"""Offline ZIP packaging for a frozen flat directory on a private local disk."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import stat
import sys
import zipfile

MANIFEST = "manifest.json"


def check_path(path, directory=False):
    """Reject links and Windows junctions. The operator must exclude concurrent writers."""
    for entry in (*path.absolute().parents, path):
        info = entry.lstat()
        if stat.S_ISLNK(info.st_mode) or getattr(info, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT:
            raise ValueError(f"linked path: {entry}")
    if directory:
        if not stat.S_ISDIR(info.st_mode):
            raise ValueError("expected a directory")
    elif not stat.S_ISREG(info.st_mode) or info.st_nlink != 1:
        raise ValueError("expected an unlinked regular file")


def payload_names(names):
    seen = {MANIFEST}
    for name in names:
        if (not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{0,119}", name)
                or name.endswith(".") or name.lower() in seen
                or re.fullmatch(r"CON|AUX|NUL|PRN|COM\d|LPT\d", name.split(".")[0].upper())):
            raise ValueError(f"unsafe or duplicate name: {name!r}")
        seen.add(name.lower())
    if len(seen) == 1:
        raise ValueError("empty bundle")


def measure(stream, output=None):
    digest = hashlib.sha256()
    size = 0
    while chunk := stream.read(1024 * 1024):
        digest.update(chunk)
        size += len(chunk)
        if output is not None:
            output.write(chunk)
    return {"bytes": size, "sha256": digest.hexdigest()}


def manifest(files):
    return (json.dumps({"version": 1, "files": files}, sort_keys=True, indent=2) + "\n").encode()


def inventory(source):
    check_path(source, directory=True)
    paths = sorted(source.iterdir())
    payload_names(p.name for p in paths)
    files = {}
    for path in paths:
        check_path(path)
        with path.open("rb") as stream:
            files[path.name] = measure(stream)
    return files


def pack(source, archive):
    files = inventory(source)
    check_path(archive.parent, directory=True)
    if archive.parent.samefile(source):
        raise ValueError("keep archive outside source")
    raw = manifest(files)
    with zipfile.ZipFile(archive, "x") as bundle:
        for name in files:
            bundle.write(source / name, name)
        bundle.writestr(MANIFEST, raw)
    anchor = hashlib.sha256(raw).hexdigest()
    verify(archive, anchor)
    return anchor


def verify(archive, anchor, destination=None):
    check_path(archive)
    with zipfile.ZipFile(archive) as bundle:
        names = bundle.namelist()
        if names.count(MANIFEST) != 1 or any(
                m.compress_type != zipfile.ZIP_STORED or m.orig_filename != m.filename
                for m in bundle.infolist()):
            raise ValueError("unexpected ZIP format")
        names.remove(MANIFEST)
        payload_names(names)
        with bundle.open(MANIFEST) as stream:
            if measure(stream)["sha256"] != anchor.lower():
                raise ValueError("manifest differs from independent digest")
        files = {}
        for name in names:
            with bundle.open(name) as stream:
                files[name] = measure(stream)
        # Compare the entire canonical inventory, including names and byte lengths.
        if manifest(files) != bundle.read(MANIFEST):
            raise ValueError("payload differs from manifest")
        if destination is not None:
            check_path(destination.parent, directory=True)
            destination.mkdir(mode=0o700)
            for name in names:
                with bundle.open(name) as stream, (destination / name).open("xb") as out:
                    measure(stream, out)
            if inventory(destination) != files:
                raise ValueError("restored files differ from manifest")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)
    create = commands.add_parser("pack")
    create.add_argument("source", type=Path)
    create.add_argument("archive", type=Path)
    for name in ("verify", "restore"):
        command = commands.add_parser(name)
        command.add_argument("archive", type=Path)
        command.add_argument("manifest_sha256")
        if name == "restore":
            command.add_argument("destination", type=Path)
    args = parser.parse_args()
    if args.action == "pack":
        anchor = pack(args.source, args.archive)
    else:
        anchor = args.manifest_sha256
        verify(args.archive, anchor, getattr(args, "destination", None))
    print("Manifest SHA-256", anchor)
    with args.archive.open("rb") as stream:
        print("ZIP SHA-256", measure(stream)["sha256"])


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, RuntimeError, zipfile.BadZipFile) as error:
        sys.exit(f"STOP: {error}")
