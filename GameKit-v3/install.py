"""Preview or add GameKit files to an existing workspace. Optionally upgrade stock 2.0 rules with backup."""
import argparse
import hashlib
import tempfile
import os
from pathlib import Path
import stat
import sys

BASE = Path(__file__).resolve().parent
PAYLOAD = BASE / "payload"


def safe(path):
    try:
        info = path.lstat()
    except FileNotFoundError:
        return
    if stat.S_ISLNK(info.st_mode) or getattr(info, "st_file_attributes", 0) & 1024:
        raise ValueError(f"Refusing a link or junction: {path}")


def plan(root, profile):
    if not root.is_dir() or root == Path(root.anchor) or root == Path.home().resolve():
        raise ValueError("Choose an existing game project folder")
    if root.is_relative_to(BASE) or BASE.is_relative_to(root):
        raise ValueError("Extract the kit outside the game folder")
    if not (PAYLOAD / "AGENTS.md").is_file() or len(list((PAYLOAD / ".agents/skills").glob("*/SKILL.md"))) != 13:
        raise ValueError("Incomplete payload. Extract the entire ZIP including dot folders")
    for source in sorted(PAYLOAD.rglob("*")):
        safe(source)
        if source.is_dir():
            continue
        rel = source.relative_to(PAYLOAD)
        if "__pycache__" in rel.parts or rel.name in (".DS_Store", "Thumbs.db"):
            continue
        dest = root
        for part in rel.parts:
            dest /= part
            safe(dest)
            if dest != root / rel and dest.exists() and not dest.is_dir():
                raise ValueError(f"Parent is a file: {dest}")
        if not dest.resolve().is_relative_to(root):
            raise ValueError("Destination escapes project")
        content = source.read_bytes()
        if profile == "fishing" and rel.as_posix() == "gamekit/PROJECT.md":
            content += b"\n" + (BASE / "profiles/fishing.md").read_bytes()
        if dest.exists():
            if not dest.is_file():
                raise ValueError(f"Expected regular file at {dest}")
            if dest.read_bytes() != content:
                yield "KEEP", rel, content
        else:
            yield "ADD", rel, content


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("folder", type=Path)
    p.add_argument("--profile", required=True, choices=["general", "fishing"])
    p.add_argument("--apply", action="store_true", help="Create missing files")
    p.add_argument("--keep-existing", action="store_true", help="Allow a partial installation and manual merge")
    p.add_argument("--upgrade-v2", action="store_true", help="Upgrade only the unchanged stock 2.0 root rules, preserving a backup")
    opt = p.parse_args()
    safe(opt.folder)
    root = opt.folder.resolve(strict=True)
    print("Target", root, "| Profile", opt.profile)
    rows = list(plan(root, opt.profile))
    old_rules = None
    backup = root / "AGENTS.gamekit-v2.backup.txt"
    rules = root / "AGENTS.md"
    if opt.upgrade_v2 and rules.is_file():
        data = rules.read_bytes()
        if hashlib.sha256(data.replace(b"\r\n", b"\n")).hexdigest() == "412c98597cd42e10ed200c30e49bbb99dc507aa8c9af200a92af3c1ace298bb0":
            safe(backup)
            if backup.exists():
                raise ValueError("Backup already exists. Review it first.")
            old_rules = data
            rows = [(k, f, c) for k, f, c in rows if f.as_posix() != "AGENTS.md"]
            print("UPGRADE stock AGENTS.md after backup", backup.name)
    conflicts = [rel for kind, rel, _ in rows if kind == "KEEP"]
    for path in conflicts:
        print("KEEP / review manually", path)
    if (root / "AGENTS.override.md").exists():
        print("Review AGENTS.override.md. Codex may prioritize it over AGENTS.md.")
    if (root / "ROBLOX_AI").exists():
        print("v1 detected. Follow guides/WINDOWS.md before starting work.")
    print(len(rows)-len(conflicts), "new files |", len(conflicts), "different existing files")
    if conflicts:
        print("Merge project rules, profiles and conflicting skills manually before use.")
        if not opt.keep_existing:
            print("No changes made. Use --keep-existing to add missing files only.")
            return 3
    if not opt.apply:
        print("Preview only. Add --apply to write.")
        return 0
    for kind, rel, content in rows:
        if kind == "ADD":
            target = root / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            with target.open("xb") as f:
                f.write(content)
            print("ADDED", rel.as_posix())
    if old_rules is not None:
        safe(rules)
        if rules.read_bytes() != old_rules:
            raise ValueError("Rules changed during install")
        with backup.open("xb") as f:
            f.write(old_rules)
        with tempfile.NamedTemporaryFile(dir=root, delete=False) as f:
            f.write((PAYLOAD / "AGENTS.md").read_bytes())
        try:
            safe(rules)
            if rules.read_bytes() != old_rules:
                raise ValueError("Rules changed during install")
            os.replace(f.name, rules)
        finally:
            Path(f.name).unlink(missing_ok=True)
    print("Review preserved files before use." if conflicts else "Done. Review any rule upgrade and its backup.")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, RuntimeError) as exc:
        print("Stopped. Review any ADDED paths before rerunning.", exc, file=sys.stderr)
        sys.exit(2)
