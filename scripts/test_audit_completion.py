"""Run missed-dispatch and interruption controls with the normal audit environment."""
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import tempfile
import unittest

import cloud_audit
from audit_checks import check_retained, read_audit, read_record


def run_case(case, work):
    if case == "omission":
        cloud_audit.SUITES = dict(cloud_audit.SUITES)
        del cloud_audit.SUITES["sound_designer"]
    elif case == "missing-pins":
        collect = cloud_audit.preflight

        def omit_pins(info):
            collect(info)
            del info["pins"]
        cloud_audit.preflight = omit_pins
    elif case == "altered":
        def change_staged(path):
            record = read_record(path)
            record["checks"]["native"]["exit"] = 7
            path.write_text(json.dumps(record))
            return read_record(path)
        cloud_audit.read_record = change_staged
    else:
        def interrupt(record, build):
            os.kill(os.getpid(), getattr(signal, case))
        cloud_audit.check_retained = interrupt
    cloud_audit.main(work)


class Completion(unittest.TestCase):
    def test_final_gate(self):
        for case in ("omission", "altered", "missing-pins", "SIGTERM", "SIGKILL"):
            with self.subTest(case=case):
                work = Path(tempfile.mkdtemp(prefix=f"chord-{case}."))
                print("Retained", work, flush=True)
                with (work / "console.log").open("wb") as out:
                    result = subprocess.run([sys.executable, "-B", __file__, case, str(work)],
                                            stdout=out, stderr=subprocess.STDOUT, timeout=240)
                console = (work / "console.log").read_text()
                self.assertNotEqual(result.returncode, 0, console)
                self.assertNotIn("PASS Linux subset", console)
                rec = read_record(work / "run.json")
                self.assertEqual(rec["state"], "incomplete")
                checks = rec["checks"]
                self.assertEqual(checks["icon"]["status"], "PASS", console)
                self.assertEqual(checks["sound_designer"]["status"],
                                 "BLOCKED" if case == "omission" else "PASS", console)
                self.assertEqual(checks["artifacts"]["status"],
                                 "BLOCKED" if case == "SIGKILL" else "FAIL", console)
                self.assertFalse((work / "run.sha256").exists())
                if case == "missing-pins":
                    self.assertIn("preflight dependency pins", checks["artifacts"]["reason"])
                    self.assertNotIn("pins", rec["environment"])
                with self.assertRaises(ValueError):
                    check_retained(rec, work / "build")
                with self.assertRaises(ValueError):
                    read_audit(work / "run.json")


if __name__ == "__main__":
    if len(sys.argv) == 3:
        run_case(sys.argv[1], Path(sys.argv[2]))
    else:
        unittest.main(verbosity=2)
