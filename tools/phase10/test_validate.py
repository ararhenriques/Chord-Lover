"""Mutation controls for the design inventory. No changes to the checkout."""
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

import validate


class Controls(unittest.TestCase):
    def test_matrix(self):
        text = (validate.DOC / "TEST_COVERAGE_MATRIX.md").read_text()
        validate.coverage(text)
        row = next(line for line in text.splitlines() if line.startswith("| V2-001 "))
        with self.assertRaises(ValueError):
            validate.coverage(text.replace("ARCH-01", "ARCH-02"))
        for replacement in ("", row + "\n" + row, row.replace("M0", "M2"), row.replace("OD-001", "OD-002"),
                            row.replace("Build", "Unknown"), row.replace("UF-037, ", "")):
            with self.subTest(change=replacement), self.assertRaises(ValueError):
                validate.coverage(text.replace(row, replacement))
        with self.assertRaises(ValueError):
            validate.coverage(text.replace("Future expansion P4", "Approved P0"))

    def test_plan(self):
        text = (validate.DOC / "TEST_COVERAGE_MATRIX.md").read_text()
        for ident, old, new in (
                ("001", "Partial B", "Retired"), ("039", "Deferred", "Partial B"),
                ("013", "Yes", "–"), ("027", "Release Device", "UI"),
                ("025", "Partial NG", "Gap"), ("025", "Partial NG", "Partial R"),
                ("042", " | Retired | –", " | Gap | –"), ("033", "Deferred", "Gap"),
                ("F-10", "Bridge Device UI Time", "Bridge Device"),
                ("P-03", "Yes", "–"), ("A-04", "Yes", "–"), ("T-04", "Yes", "–")):
            row = next(line for line in text.splitlines() if line.startswith("| V2-" + ident + " "))
            with self.subTest(ident=ident, change=new):
                self.assertIn(old, row)
                with self.assertRaises(ValueError):
                    validate.coverage(text.replace(row, row.replace(old, new)))

    def test_inert(self):
        common = [("workflow_dispatch", "push"), ("false", "true"),
                  ("permissions: {}", "permissions: write-all"),
                  ("    if:", "    permissions: write-all\n    if:"),
                  ("    if:", "    continue-on-error: true\n    if:"),
                  ("ubuntu-24.04", "self-hosted"), ("shell: bash", "shell: sh"),
                  ("bash tools/phase10/run-linux.sh", "echo")]
        variants = {"native.yml": [(", Release", ""), ("fail-fast: false", "fail-fast: true")],
                    "audit.yml": [("set -euo pipefail", "set -eu"), ("python3 -B", "echo")]}
        with TemporaryDirectory() as directory:
            for name, cases in variants.items():
                path = Path(directory) / name
                source = (validate.HERE / "workflows" / name).read_text()
                path.write_text(source)
                validate.workflow(path)
                for old, new in common + cases:
                    with self.subTest(name=name, change=new):
                        self.assertIn(old, source)
                        path.write_text(source.replace(old, new))
                        with self.assertRaises(ValueError):
                            validate.workflow(path)


if __name__ == "__main__":
    unittest.main()
