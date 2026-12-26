"""Run from the extracted kit. All mutable fixtures use temporary directories."""
from pathlib import Path
import tempfile
import unittest
import subprocess
import sys
import os

BASE = Path(__file__).resolve().parents[1]


class KitTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name) / "Demo game"
        self.root.mkdir()
        self.checkpoint = self.root / "gamekit/checkpoint.py"

    def call(self, *args, code=0):
        r = subprocess.run([sys.executable, *map(str, args)], capture_output=True, text=True)
        self.assertEqual(r.returncode, code, r.stderr + r.stdout)
        return r.stdout

    def install(self, *opts, profile="general", code=0):
        return self.call(BASE / "install.py", self.root, "--profile", profile, *opts, code=code)

    def test_preview(self):
        self.install()
        self.assertEqual(list(self.root.iterdir()), [])

    def test_repeat(self):
        self.install("--apply")
        self.assertIn("0 new files", self.install("--apply"))
        self.assertEqual(len(list(self.root.glob(".agents/skills/*/SKILL.md"))), 13)
        self.assertNotIn("Fishing project", (self.root / "gamekit/PROJECT.md").read_text(encoding="utf8"))

    def test_existing(self):
        a = self.root / "AGENTS.md"
        a.write_text("TEAM")
        self.install("--apply", code=3)
        self.assertFalse(self.checkpoint.exists())
        self.install("--keep-existing", "--apply")
        self.assertEqual(a.read_text(), "TEAM")
        self.assertTrue(self.checkpoint.exists())

    def test_fishing(self):
        self.install("--apply", profile="fishing")
        self.assertIn("teammate owns all fish", (self.root / "gamekit/PROJECT.md").read_text(encoding="utf8"))

    def test_switch(self):
        self.install("--apply")
        path = self.root / "file with spaces"
        path.write_text("A")
        rec = [self.checkpoint, "record", "--", path.name, "new"]
        self.call(*rec)
        self.call(*rec, code=2)
        self.call(self.checkpoint, "check")
        path.write_text("B")
        (self.root / "new").write_text("new")
        out = self.call(self.checkpoint, "check", code=1)
        self.assertIn("CREATED new", out)
        self.assertIn("MODIFIED file with spaces", out)
        self.call(self.checkpoint, "record", "--replace", "--", path.name)
        path.unlink()
        self.assertIn("DELETED", self.call(self.checkpoint, "check", code=1))

    def test_escape(self):
        self.install("--apply")
        for arg in ("../sibling", "C:/Windows/file", ".git/config", "gamekit"):
            self.call(self.checkpoint, "record", "--", arg, code=2)

    def test_link(self):
        target = self.root.parent / "sibling"
        target.mkdir()
        try:
            (self.root / ".agents").symlink_to(target, target_is_directory=True)
        except OSError:
            self.skipTest("Link creation unavailable")
        self.install("--apply", code=2)
        self.assertFalse(any(target.iterdir()))

    def test_frame_report(self):
        report = BASE / "tools/frame_report.py"
        out = self.call(report, BASE / "examples/frames-synthetic.csv", "--budget-ms", "16.67")
        for expected in ("n=20", "median=16.50", "p95=21.00", "max=58.00", "over=10/20"):
            self.assertIn(expected, out)
        bad = self.root / "bad.csv"
        bad.write_text("frame_ms\nNaN\n")
        self.call(report, bad, "--budget-ms", "16", code=2)

    def test_rewards(self):
        self.assertIn("PASS", self.call(BASE / "examples/reward_model.py"))


if __name__ == "__main__":
    unittest.main(verbosity=2)
