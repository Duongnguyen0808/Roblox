"""Compare explicit project files across sessions. Python 3.10+, standard library."""
import argparse
import hashlib
import json
import os
from pathlib import Path, PureWindowsPath
import stat
import sys
import tempfile

ROOT = Path(__file__).resolve().parent.parent
STATE = ROOT / "gamekit" / ".local" / "baseline.json"


def checked(raw):
    if not isinstance(raw, str) or not raw or any(ord(c) < 32 for c in raw):
        raise ValueError("Use project-relative file names only")
    path = Path(raw)
    win = PureWindowsPath(raw)
    if (path.anchor or win.anchor or ".." in path.parts or ".." in win.parts
            or ":" in raw or not path.parts or win.is_reserved()
            or any(part.endswith((" ", ".")) for part in win.parts)):
        raise ValueError("Invalid relative file name")
    cur = ROOT
    for part in path.parts:
        cur = cur / part
        try:
            info = cur.lstat()
        except FileNotFoundError:
            continue
        if stat.S_ISLNK(info.st_mode) or getattr(info, "st_file_attributes", 0) & 1024:
            raise ValueError("Links and junctions are excluded")
    if not cur.resolve().is_relative_to(ROOT):
        raise ValueError("Path outside the project")
    return cur


def fingerprint(raw):
    file = checked(raw)
    if file.is_relative_to(STATE.parent) or ".git" in [s.lower() for s in file.relative_to(ROOT).parts]:
        raise ValueError("Exclude internal state and version control data")
    try:
        meta = file.stat()
    except FileNotFoundError:
        return None
    if not stat.S_ISREG(meta.st_mode):
        raise ValueError("Specify individual regular files")
    h = hashlib.sha256()
    with file.open("rb") as stream:
        for chunk in iter(lambda: stream.read(262144), b""):
            h.update(chunk)
    after = file.stat()
    if (after.st_size, after.st_mtime_ns, after.st_ino) != (meta.st_size, meta.st_mtime_ns, meta.st_ino):
        raise ValueError("File changed during read. Retry after writes stop")
    return h.hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(required=True, dest="op")
    rec = sub.add_parser("record")
    rec.add_argument("--replace", action="store_true")
    rec.add_argument("files", nargs="+")
    sub.add_parser("check")
    args = parser.parse_args()
    checked(STATE.relative_to(ROOT).as_posix())
    if args.op == "record":
        entries = {checked(x).relative_to(ROOT).as_posix(): fingerprint(x) for x in args.files}
        data = json.dumps({"format": 1, "files": entries}, indent=2) + "\n"
        STATE.parent.mkdir(exist_ok=True)
        if args.replace:
            with tempfile.NamedTemporaryFile(dir=STATE.parent, mode="w", delete=False, encoding="utf8") as f:
                f.write(data)
            try:
                os.replace(f.name, STATE)
            finally:
                Path(f.name).unlink(missing_ok=True)
        else:
            with STATE.open("x", encoding="utf8") as f:
                f.write(data)
        print("Recorded", len(entries), "selected paths. No backup was made.")
        return 0
    data = json.loads(STATE.read_text(encoding="utf8"))
    if (not isinstance(data, dict) or data.get("format") != 1 or
            not isinstance(data.get("files"), dict) or not data["files"]):
        raise ValueError("Unrecognized baseline")
    changed = False
    for name, before in data["files"].items():
        after = fingerprint(name)
        if before != after:
            changed = True
            print("CREATED" if before is None else "DELETED" if after is None else "MODIFIED", name)
    if not changed:
        print("No content differences in the selected paths.")
    return int(changed)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, OSError, RuntimeError) as exc:
        print("Cannot compare or record:", exc, file=sys.stderr)
        sys.exit(2)
