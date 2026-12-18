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

    def test_inert(self):
        source = (validate.HERE / "workflows/native.yml").read_text()
        with TemporaryDirectory() as directory:
            path = Path(directory) / "native.yml"
            for old, new in (("workflow_dispatch", "push"), ("false", "true"),
                             ("permissions: {}", "permissions: write-all"), (", Release", "")):
                path.write_text(source.replace(old, new))
                with self.subTest(change=new), self.assertRaises(ValueError):
                    validate.workflow(path)


if __name__ == "__main__":
    unittest.main()
