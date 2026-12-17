"""Offline custody controls and Linux rehearsal. No account or permission tests."""
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from zipfile import ZipFile

from evidence_bundle import MANIFEST, pack, verify

DOC = Path(__file__).resolve().parents[1] / "docs/infrastructure"
SAMPLE = DOC / "fixtures/EX-REG-1-v001.zip"
ANCHOR = "6ea5c0d87198b50f883be8aaf2f3755987ad69ca961cbdaf7fbfc7f9fcb27ef6"


class BundleTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name).resolve()
        self.source = self.root / "source"
        self.source.mkdir()
        self.log = self.source / "failure.log"
        self.log.write_bytes(b"FAIL\r\n\x00")
        self.archive = self.root / "original.zip"
        self.anchor = pack(self.source, self.archive)
        self.restore = self.root / "restored"

    def test_round_trip_and_no_replacement(self):
        original = self.archive.read_bytes()
        verify(self.archive, self.anchor, self.restore)
        restored = self.restore / self.log.name
        self.assertEqual(restored.read_bytes(), b"FAIL\r\n\x00")
        self.assertEqual(self.log.read_bytes(), restored.read_bytes())
        restored.write_bytes(b"sentinel")
        with self.assertRaises(FileExistsError):
            verify(self.archive, self.anchor, self.restore)
        self.assertEqual(restored.read_bytes(), b"sentinel")
        with self.assertRaises(FileExistsError):
            pack(self.source, self.archive)
        self.assertEqual(original, self.archive.read_bytes())
        with self.assertRaises(ValueError):
            pack(self.source, self.source / "nested.zip")

    def test_missing_and_replaced_pair(self):
        replacement = self.root / "replacement.zip"
        with self.assertRaises(FileNotFoundError):
            verify(replacement, self.anchor, self.restore)
        self.log.write_bytes(b"PASS")
        new_anchor = pack(self.source, replacement)
        self.assertNotEqual(new_anchor, self.anchor)
        with self.assertRaisesRegex(ValueError, "manifest differs"):
            verify(replacement, self.anchor, self.restore)
        self.assertFalse(self.restore.exists())

    def test_changed_missing_extra_and_unsafe_members(self):
        with ZipFile(self.archive) as source:
            raw = source.read(MANIFEST)
        for n, names in enumerate([[self.log.name], [], ["extra"], ["../outside"], ["A", "a"],
                                   ["CON.txt"], ["name:stream"], ["MANIFEST.json"]]):
            with self.subTest(names=names):
                changed = self.root / f"bad{n}.zip"
                with ZipFile(changed, "x") as out:
                    out.writestr(MANIFEST, raw)
                    for name in names:
                        out.writestr(name, b"changed")
                with self.assertRaises(ValueError):
                    verify(changed, self.anchor, self.restore)
                self.assertFalse(self.restore.exists())

    @unittest.skipUnless(sys.platform == "linux", "Linux link control")
    def test_linked_paths(self):
        alias = self.root / "alias"
        alias.symlink_to(self.source, target_is_directory=True)
        with self.assertRaises(ValueError):
            verify(self.archive, self.anchor, alias / "restore")
        (self.source / "link").symlink_to(self.log)
        with self.assertRaises(ValueError):
            pack(self.source, self.root / "linked.zip")

    @unittest.skipUnless(sys.platform == "linux", "LF stdout reference lane")
    def test_recover_and_replay(self):
        self.assertEqual(sha256(SAMPLE.read_bytes()).hexdigest(),
                         "687e208180f7fbea9fdef3687cccef40890652e50cacd20599af5c69bfac6c87")
        verify(SAMPLE, ANCHOR, self.restore)

        def read(name):
            return (self.restore / name).read_bytes()

        doc = read("KNOWLEDGE_EXAMPLES.md")
        self.assertEqual(doc, (DOC / "KNOWLEDGE_EXAMPLES.md").read_bytes())
        self.assertEqual(read("fixture.py"), doc.split(b"```python\n")[1].split(b"```")[0])
        self.assertEqual(read("EX-F-1.txt"), doc.split(b"```text\n")[1].split(b"```")[0])
        self.assertEqual(read("before.stdout"), read("EX-F-1.txt"))
        reviewed = (DOC / "INFRASTRUCTURE_INTEGRATION_REVIEW.md").read_text(encoding="utf-8")
        self.assertIn(sha256(read("fixture.py")).hexdigest(), reviewed)
        runs = json.loads(read("records.json"))["runs"]
        self.assertEqual(len({run["id"] for run in runs}), 3)
        for run, mode, exit_code in zip(runs, ["before", "after", "stale-reader"], [1, 0, 1], strict=True):
            result = subprocess.run([sys.executable, "-I", "-B", "fixture.py", mode],
                                    cwd=self.restore, capture_output=True, timeout=10)
            self.assertEqual(result.returncode, exit_code)
            self.assertEqual(run["actualExit"], exit_code)
            self.assertEqual(result.stderr, b"")
            self.assertEqual(read(mode + ".stderr"), b"")
            self.assertEqual(result.stdout, read(mode + ".stdout"))
            self.assertEqual(sha256(result.stdout).hexdigest(), run["stdoutSha256"])
            self.assertIn(run["stdoutSha256"], reviewed)


if __name__ == "__main__":
    unittest.main(verbosity=2)
