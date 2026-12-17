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
        line = '    fx_audition_tween.tween_property(self, "modulate:a", alpha, duration)'
        callback = '    fx_audition_tween.tween_callback(func(): modulate.a = alpha)'
        faults = {
            "paused": line + "\n    fx_audition_tween.pause()",
            "wrong_target": line.replace(", alpha,", ", 0.6,"),
            "long": line.replace("duration)", "0.6)"),
            "short": line.replace("duration)", "0.06)"),
            "delayed_jump": "    fx_audition_tween.tween_interval(0.5)\n" + callback,
            "on_time_jump": "    fx_audition_tween.tween_interval(duration)\n" + callback,
        }
        for case, fps in (("normal", None), ("stable", 60), ("slow", 10), ("slower", 5),
                          ("paused", 10), ("wrong_target", 10), ("long", 60), ("short", 60),
                          ("delayed_jump", 60), ("on_time_jump", 60)):
            with self.subTest(case=case):
                work = Path(tempfile.mkdtemp(prefix=f"chord-fade-{case}."))
                print("Retained", work, flush=True)
                project = work / "godot"
                shutil.copytree(ROOT / "godot", project)
                self.assertFalse((project / ".godot").exists(), "fresh unimported project required")
                script = project / "scripts/sound_designer.gd"
                if case in faults:
                    source = script.read_text()
                    self.assertEqual(source.count(line), 1)
                    script.write_text(source.replace(line, faults[case]))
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
                    if phase == "suite" and case in faults:
                        self.assertNotEqual(result.returncode, 0, log)
                        for action in ("holding", "releasing"):
                            prefix = f"SOUND DESIGNER TEST FAILED: {action} "
                            if case in ("paused", "wrong_target"):
                                self.assertIn(prefix + ("a non-Filter" if action == "holding" else "an FX"), log)
                            if case in ("delayed_jump", "on_time_jump"):
                                self.assertIn(prefix + "interpolates", log)
                            if case in ("long", "short", "delayed_jump"):
                                self.assertIn(prefix + "completes a 120 ms", log)
                            if case in ("long", "short"):
                                self.assertNotIn(prefix + "interpolates", log)
                            if case == "on_time_jump":
                                self.assertNotIn(prefix + "completes a 120 ms", log)
                    else:
                        marker = "Chord Lover sound designer tests passed." if phase == "suite" else None
                        check_output(result.returncode, log, marker, engine=True)
                    if phase == "suite":
                        self.assertEqual(log.count("FX fade target="), 2, log)


if __name__ == "__main__":
    unittest.main(verbosity=2)
