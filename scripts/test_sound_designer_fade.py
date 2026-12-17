"""Exercise both fades on fresh imports, including a slow frame and broken tweens."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

from audit_checks import ENGINE, check_output
from provenance import ROOT


class Fade(unittest.TestCase):
    def test_fresh_imports(self):
        for case, fps in (("normal", None), ("slow", 10), ("slower", 5),
                          ("paused", 10), ("wrong_target", 10)):
            with self.subTest(case=case):
                work = Path(tempfile.mkdtemp(prefix=f"chord-fade-{case}."))
                print("Retained", work, flush=True)
                project = work / "godot"
                shutil.copytree(ROOT / "godot", project)
                self.assertFalse((project / ".godot").exists(), "fresh unimported project required")
                script = project / "scripts/sound_designer.gd"
                line = '    fx_audition_tween.tween_property(self, "modulate:a", alpha, duration)'
                if case in ("paused", "wrong_target"):
                    source = script.read_text()
                    self.assertEqual(source.count(line), 1)
                    replacement = (line + "\n    fx_audition_tween.pause()" if case == "paused"
                                   else line.replace(", alpha,", ", 0.6,"))
                    script.write_text(source.replace(line, replacement))
                env = dict(os.environ, HOME=str(work), XDG_CACHE_HOME=str(work / "cache"),
                           XDG_DATA_HOME=str(work / "data"), XDG_CONFIG_HOME=str(work / "config"))
                args = ["godot", "--headless", "--path", str(project)]
                for phase, opts in (("import", ["--editor", "--import"]),
                                    ("suite", (["--fixed-fps", str(fps)] if fps else []) +
                                     ["--script", "res://tests/sound_designer_test.gd"])):
                    with (work / (phase + ".log")).open("wb") as out:
                        result = subprocess.run(args + opts, env=env, stdout=out,
                                                stderr=subprocess.STDOUT, timeout=90)
                    log = (work / (phase + ".log")).read_text()
                    self.assertIn("Godot Engine v" + ENGINE, log)
                    if phase == "suite" and case in ("paused", "wrong_target"):
                        self.assertNotEqual(result.returncode, 0, log)
                        self.assertIn("SOUND DESIGNER TEST FAILED: holding", log)
                        self.assertIn("SOUND DESIGNER TEST FAILED: releasing", log)
                    else:
                        marker = "Chord Lover sound designer tests passed." if phase == "suite" else None
                        check_output(result.returncode, log, marker, engine=True)
                    if phase == "suite":
                        self.assertEqual(log.count("FX fade target="), 2, log)


if __name__ == "__main__":
    unittest.main(verbosity=2)
