"""Run with python3 -B scripts/test_provenance.py. Only synthetic local Git refs."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

import cloud_audit as audit
from provenance import PINS, ROOT, digest, git, source, verify


class Controls(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.repo = self.root / "repo"
        self.repo.mkdir()
        git(self.repo, "init", "-q", "-b", "main")
        (self.repo / ".gitignore").write_text("*.so\n")
        self.file = self.repo / "input.h"
        self.file.write_text("approved")
        git(self.repo, "add", ".")
        self.commit()
        self.pin = git(self.repo, "rev-parse", "HEAD")
        git(self.repo, "remote", "add", "origin", str(self.repo))
        git(self.repo, "fetch", "-q", "origin")
        self.inspect()

    def commit(self):
        git(self.repo, "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
            "commit", "-qam", "fixture")

    def inspect(self):
        source({}, self.repo, str(self.repo))

    def test_stale(self):
        self.file.write_text("new")
        self.commit()
        git(self.repo, "checkout", "-q", "--detach", self.pin)
        with self.assertRaisesRegex(ValueError, "stale"):
            self.inspect()

    def test_modified(self):
        self.file.write_text("override")
        with self.assertRaisesRegex(ValueError, "dirty"):
            self.inspect()

    def test_cache(self):
        before, after = {}, {}
        verify(self.repo, self.pin, before)
        git(self.repo, "update-index", "--assume-unchanged", "input.h")
        self.file.write_text("tampered")
        with self.assertRaisesRegex(ValueError, "modified bytes"):
            verify(self.repo, self.pin, {})
        self.file.write_text("approved")
        verify(self.repo, self.pin, after)
        self.assertEqual(before, after)
        (self.repo / "override.h").touch()
        with self.assertRaisesRegex(ValueError, "dirty"):
            verify(self.repo, self.pin, {})

    def test_moved_ref(self):
        git(self.repo, "tag", "binding")
        self.file.write_text("new")
        self.commit()
        git(self.repo, "tag", "-f", "binding")
        git(self.repo, "checkout", "-q", "--detach", self.pin)
        with self.assertRaisesRegex(ValueError, "moved"):
            verify(self.repo, self.pin, {}, git(self.repo, "rev-parse", "binding"))

    def test_ignored(self):
        (self.repo / "stale.so").touch()
        with self.assertRaisesRegex(ValueError, "dirty"):
            self.inspect()

    def run_plan(self, effect):
        with patch.object(audit, "preflight", side_effect=effect):
            with self.assertRaises((FileNotFoundError, KeyboardInterrupt)):
                audit.audit(self.root)
        checks = json.loads((self.root / "run.json").read_text())["checks"]
        self.assertEqual(list(checks), audit.PLAN)
        self.assertEqual(checks["sound_designer"]["status"], "BLOCKED")
        return checks

    def test_missing(self):
        checks = self.run_plan(lambda info: audit.require({"tools": {"git": None}}))
        self.assertEqual(checks["preflight"]["status"], "BLOCKED")

    def process(self, code):
        result = subprocess.run([sys.executable, "-c", "print('passed'); " + code],
                                text=True, capture_output=True)
        audit.check_output(result.returncode, result.stdout + result.stderr, "passed", True)

    def test_nonzero(self):
        with self.assertRaisesRegex(ValueError, "exit 7"):
            self.process("raise SystemExit(7)")

    def test_error(self):
        with self.assertRaisesRegex(ValueError, "ERROR"):
            self.process("print('SCRIPT ERROR: bad input')")

    def test_interrupt(self):
        self.assertEqual(self.run_plan(KeyboardInterrupt)["preflight"]["status"], "FAIL")

    def test_unsupported(self):
        self.assertEqual(self.run_plan(KeyboardInterrupt)["recordings"]["status"], "SKIPPED")

    def test_foreign(self):
        dest = self.root / "oboe"
        dest.mkdir()
        sentinel = dest / "keep"
        sentinel.write_bytes(b"foreign")
        before = digest(sentinel)
        setup = (ROOT / "scripts/cloud-setup.sh").read_text()
        function = setup[setup.index("ensure_dependency_checkout()"):setup.index("prepare_dependency_sources()")]
        result = subprocess.run(["bash", "-eu", "-c", function +
                                 'SCRIPT_DIR=$1; ensure_dependency_checkout nonexistent fixture "$2" "$3"',
                                 "fixture", ROOT / "scripts", PINS["oboe"], dest], capture_output=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(before, digest(sentinel))
        print("sentinel before/after", before, digest(sentinel))


if __name__ == "__main__":
    unittest.main(verbosity=2)
