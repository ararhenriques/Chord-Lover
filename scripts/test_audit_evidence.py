"""Replay negative controls against copies of a current, successful Linux audit."""
import copy
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

import audit_checks as evidence
from audit_checks import check_output
from provenance import digest, manifest


class Evidence(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.record = evidence.read_audit(run)
        cls.info = cls.record["environment"]
        cls.checks = cls.record["checks"]
        print(cls.info["head"], cls.record["id"])

    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.work = Path(temp.name)
        for name in ("build", "native", "godot"):
            shutil.copytree(run.parent / name, self.work / name, symlinks=True)
        self.build = self.work / "build"

    def test_clean(self):
        inputs, records = evidence.verify_rules(self.build, self.info)
        self.assertEqual(inputs, self.record["compiler_inputs"])
        self.assertEqual(records, self.record["rules"])
        self.assertEqual(evidence.pcm(self.build / "demo.wav"), self.checks["wav"]["sha256"])
        self.assertEqual(manifest(self.build), self.record["artifacts"])
        evidence.check_retained(self.record, self.build)
        for name in ("import", *evidence.SUITES):
            self.validate(name)

    def test_rule_substitution(self):
        path = self.build / "render_demo.d"
        original = path.read_text()
        harmony = (self.build / "harmony.d").read_text()
        target, source = evidence.RULES[path.name]
        forced = subprocess.check_output(["g++", *evidence.FLAGS, "-include", "sys/utsname.h",
                                          "-M", "-MT", target, source], cwd=self.build, text=True)
        self.assertIn("utsname.h", forced)
        for label, data in (("copied harmony", harmony), ("empty", ""), ("duplicate", original * 2),
                            ("wrong target", original.replace("render_demo:", "fake:")),
                            ("wrong source", original.replace(source, "../native/src/harmony.cpp")),
                            ("missing headers", f"{target}: {source}\n"), ("forced include", forced)):
            path.write_text(data)
            with self.subTest(case=label), self.assertRaises(ValueError):
                evidence.verify_rules(self.build, self.info)
        path.write_text(original)
        renamed = path.rename(self.build / "renamed.d")
        with self.assertRaises(ValueError):
            evidence.verify_rules(self.build, self.info)
        renamed.unlink()
        with self.assertRaises(ValueError):
            evidence.verify_rules(self.build, self.info)

    def test_restored_clean_depfile(self):
        dep = self.build / "render_demo.d"
        exe = self.build / "render_demo"
        clean = dep.read_bytes()
        original = digest(exe)
        cmd = evidence.command("link-demo", self.build, self.info)
        subprocess.run(cmd, cwd=self.build, check=True)
        self.assertEqual(digest(exe), original)
        subprocess.run([*cmd, "-include", "sys/utsname.h"], cwd=self.build, check=True)
        self.assertIn(b"utsname.h", dep.read_bytes())
        changed = digest(exe)
        self.assertNotEqual(original, changed)
        dep.write_bytes(clean)
        with self.assertRaisesRegex(ValueError, "rebuild mismatch at link-demo"):
            evidence.verify_rules(self.build, self.info)
        # Recollect after the substitution, including every downstream hash.
        revised = copy.deepcopy(self.record)
        revised["rules"]["render_demo.d"]["output_sha256"] = changed
        revised["checks"]["link-demo"]["produced"]["render_demo"] = changed
        revised["checks"]["render"]["consumed"]["render_demo"] = changed
        revised["artifacts"]["render_demo"] = changed
        with self.assertRaisesRegex(ValueError, "rebuild mismatch at link-demo"):
            evidence.check_retained(revised, self.build)

    def test_swapped_object(self):
        shutil.copyfile(self.build / "sample_data.o", self.build / "harmony.o")
        with self.assertRaisesRegex(ValueError, "rebuild mismatch at compile"):
            evidence.verify_rules(self.build, self.info)

    def test_execution_records(self):
        for name in evidence.REQUIRED_CHECKS:
            revised = copy.deepcopy(self.record)
            del revised["checks"][name]
            with self.subTest(missing=name), self.assertRaises(ValueError):
                evidence.check_retained(revised, self.build)
        for field, value in (("exit", 7), ("exit", False), ("exit", None), ("command", None),
                             ("command", ["true"]), ("status", "SKIPPED"), ("status", "BLOCKED")):
            revised = copy.deepcopy(self.record)
            row = revised["checks"]["native"]
            if value is None:
                del row[field]
            else:
                row[field] = value
            with self.subTest(field=field, value=value), self.assertRaises(ValueError):
                evidence.check_retained(revised, self.build)
        revised = copy.deepcopy(self.record)
        for key in ("command", "exit", "log_sha256"):
            del revised["checks"]["native"][key]
        del revised["artifacts"]["native.log"]
        (self.build / "native.log").unlink()
        with self.assertRaises(ValueError):
            evidence.check_retained(revised, self.build)

    def test_preflight_contract(self):
        # Give each altered terminal record a matching receipt to reach semantic readback.
        caps = self.info["capabilities"]
        pins = self.info["pins"]
        mutations = [
            (("environment", "pins"), None), (("missing",), None), (("limitations",), None),
            (("missing",), self.record["missing"][:-1]), (("missing",), []),
            (("limitations",), "All platforms verified"), (("environment", "capabilities"), {}),
            (("environment", "capabilities", "extra_lane"), True),
            (("environment", "tools", "adb"), None), (("environment", "profile"), "/tmp"),
            (("environment", "tools", "ar", "version"), "unverified"),
            (("environment", "extensions"), {"linux.so": "unverified"}),
        ]
        for key in pins:
            mutations += [(("environment", "pins", key), None), (("environment", "pins", key), "0" * 40)]
        for key, value in caps.items():
            mutations += [(("environment", "capabilities", key), wrong) for wrong in (None, not value, int(value))]
        path = self.work / "run.json"
        for keys, value in mutations:
            with self.subTest(keys=keys, value=value):
                changed = copy.deepcopy(self.record)
                parent = changed
                for key in keys[:-1]:
                    parent = parent[key]
                if value is None:
                    del parent[keys[-1]]
                else:
                    parent[keys[-1]] = value
                path.write_text(json.dumps(changed))
                path.with_name("run.sha256").write_text(digest(path) + "\n")
                with self.assertRaises(ValueError) as failure:
                    evidence.read_audit(path)
                print("Reader rejected", ".".join(keys), repr(value), str(failure.exception))

    def test_reader_cancellation(self):
        receipt = digest(run.with_name("run.sha256"))
        reader = subprocess.Popen([sys.executable, "-B", evidence.__file__, run],
                                  stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        try:
            # Some Linux kernels omit /proc/PID/task/PID/children. Identify the
            # actual compiler by name, its group leader's parent, and its rebuild cwd.
            def parent(pid):
                return int(Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()[1])

            deadline = time.monotonic() + 60
            group = []
            while not group:
                self.assertIsNone(reader.poll(), "reader exited before independent compilation")
                for entry in Path("/proc").glob("[0-9]*"):
                    try:
                        if (entry / "comm").read_text().strip() != "cc1plus":
                            continue
                        pid = int(entry.name)
                        pgid = os.getpgid(pid)
                        if parent(pgid) != reader.pid:
                            continue
                        cwd = (entry / "cwd").readlink()
                        if cwd.parent.name.startswith("chord-rebuild."):
                            group = [pgid, parent(pid), pid]
                            break
                    except (FileNotFoundError, ProcessLookupError):
                        continue
                self.assertLess(time.monotonic(), deadline, "active rebuild was never observed")
                if not group:
                    time.sleep(0.01)
            reader.terminate()
            output, _ = reader.communicate(timeout=6)
        finally:
            if reader.poll() is None:
                reader.terminate()
                try:
                    reader.communicate(timeout=6)
                except subprocess.TimeoutExpired:
                    reader.kill()
                    reader.communicate()
            reader.stdout.close()
        print("TERM during independent compile", cwd, group, reader.returncode, output.strip())
        self.assertNotEqual(reader.returncode, 0)
        self.assertIn("Independent verification interrupted", output)
        self.assertNotIn("Verified Linux subset", output)
        with self.assertRaises(ProcessLookupError):
            os.killpg(pgid, 0)
        self.assertFalse(any(Path(f"/proc/{p}").exists() for p in group))
        self.assertFalse(cwd.parent.exists())
        self.assertEqual(digest(run.with_name("run.sha256")), receipt)
        self.assertEqual(run.with_name("run.sha256").read_text(), digest(run) + "\n")

    def test_changed_records(self):
        for section, key, value in (("compiler_inputs", "system", {}), ("rules", "render_demo.d", {}),
                                    ("generated", "uid_cache.bin", "changed")):
            revised = copy.deepcopy(self.record)
            revised[section][key] = value
            with self.subTest(section=section), self.assertRaises(ValueError):
                evidence.check_retained(revised, self.build)
        for name, field, value in (("link-demo", "consumed", {}), ("compile", "produced", {}),
                                   ("sound_designer", "status", "BLOCKED"), ("smoke", "reason", "optional"),
                                   ("recordings", "status", "PASS"), ("snapshot", "exit", 0)):
            revised = copy.deepcopy(self.record)
            revised["checks"][name][field] = value
            with self.subTest(name=name), self.assertRaises(ValueError):
                evidence.check_retained(revised, self.build)

    def test_reader_receipt_and_duplicate_rows(self):
        path = self.work / "run.json"
        shutil.copyfile(run.with_name("run.sha256"), self.work / "run.sha256")
        path.write_text(json.dumps(dict(self.record, id="changed")))
        with self.assertRaisesRegex(ValueError, "receipt mismatch"):
            evidence.read_audit(path)
        text = run.read_text().replace('"native": {', '"native": {}, "native": {', 1)
        path.write_text(text)
        (self.work / "run.sha256").write_text(digest(path) + "\n")
        with self.assertRaisesRegex(ValueError, "duplicate evidence key native"):
            evidence.read_audit(path)

    def test_tool_substitution(self):
        for name in ("g++", "godot"):
            wrapper = self.build / name
            wrapper.write_text(f'#!/bin/sh\nexec "{self.info["tools"][name]["path"]}" "$@"\n')
            wrapper.chmod(0o700)
            with patch.dict(os.environ, PATH=f'{self.build}:{os.environ["PATH"]}'):
                entry = dict(self.info["tools"][name], path=str(wrapper), sha256=digest(wrapper))
                with self.assertRaisesRegex(ValueError, "unverified"):
                    evidence.tool({"tools": {name: entry}}, name)

    def validate(self, name, output=None):
        if output is None:
            output = (self.build / (name + ".log")).read_text()
        check_output(0, output, engine=True)
        evidence.check_engine(name, output, self.work, self.info)

    def test_incomplete_import(self):
        cache = self.work / "godot/.godot"
        for rel in evidence.IMPORTS:
            path = cache / rel
            raw = path.read_bytes()
            path.unlink()
            with self.subTest(missing=rel), self.assertRaises(ValueError):
                self.validate("import")
            path.write_bytes(raw)
        cache.rename(self.work / "saved")
        cache.mkdir()
        with self.assertRaises(ValueError):
            self.validate("import")
        with self.assertRaises(ValueError):
            self.validate("import", "")

    def test_false_success(self):
        for name, label in evidence.SUITES.items():
            marker = f"Chord Lover {label} passed."
            log = (self.build / (name + ".log")).read_text()
            for case in (marker, log.split(marker)[0], log.split(marker)[0] + marker,
                         log.replace(f"{name}_test.gd", "other.gd"),
                         log + "Segmentation fault (core dumped)\n", log + "Aborted (core dumped)\n"):
                with self.subTest(name=name), self.assertRaises(ValueError):
                    self.validate(name, case)
            if name in evidence.COUNTS:
                with self.assertRaises(ValueError):
                    self.validate(name, log.replace("checks run:", "truncated:"))
            script = self.work / f"godot/tests/{name}_test.gd"
            script.write_text("extends SceneTree\n")
            with self.assertRaises(ValueError):
                self.validate(name)

    def test_missing_preview(self):
        preview = self.build / evidence.PREVIEW
        preview.unlink()
        with self.assertRaises(ValueError):
            self.validate("icon")
        preview.write_bytes(b"\x89PNG\r\n\x1a\n")
        with self.assertRaises(ValueError):
            self.validate("icon")

    def test_retained_wav_and_logs(self):
        wav = self.build / "demo.wav"
        data = wav.read_bytes()
        for replacement in (b"short", data[:-2], data[:-1] + bytes([data[-1] ^ 1]), None):
            wav.unlink()
            if replacement is not None:
                wav.write_bytes(replacement)
            with self.subTest(size=replacement and len(replacement)):
                self.reject_at_collection_and_final()
            wav.write_bytes(data)
        for path in self.build.glob("*.log"):
            data = path.read_bytes()
            path.write_bytes(data + b"changed")
            self.reject_at_collection_and_final()
            path.write_bytes(data)

    def reject_at_collection_and_final(self):
        for record in (dict(self.record, artifacts=manifest(self.build)), self.record):
            with self.assertRaises(ValueError):
                evidence.check_retained(record, self.build)


if __name__ == "__main__":
    run = Path(sys.argv.pop(1)).resolve()
    unittest.main(verbosity=2)
