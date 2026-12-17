"""Run with python3 -B scripts/test_provenance.py. Only synthetic local Git refs."""
import json
import os
import shutil
import time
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

    def test_stack_graph(self):
        git(self.repo, "checkout", "-qb", "stack")
        self.file.write_text("review")
        self.commit()
        git(self.repo, "fetch", "-q", "origin")
        stack = git(self.repo, "rev-parse", "HEAD")
        git(self.repo, "checkout", "-q", "--detach")
        self.file.write_text("child")
        self.commit()
        child = git(self.repo, "rev-parse", "HEAD")

        def check(candidate, root=self.repo):
            source({}, root, str(self.repo), "stack", candidate)

        check(child)
        with self.assertRaisesRegex(ValueError, "target base"):
            source({}, self.repo, str(self.repo), "stack", child, self.pin)
        unrelated = git(self.repo, "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                        "commit-tree", "HEAD^{tree}", "-m", "unrelated")
        git(self.repo, "checkout", "-q", "--detach", unrelated)
        with self.assertRaises(subprocess.CalledProcessError):
            check(unrelated)
        git(self.repo, "replace", "--graft", unrelated, stack)
        with self.assertRaisesRegex(ValueError, "replacement"):
            check(unrelated)
        git(self.repo, "replace", "-d", unrelated)
        linked = self.root / "linked"
        git(self.repo, "worktree", "add", "-q", "--detach", linked, unrelated)
        graft = self.repo / ".git/info/grafts"
        graft.write_text(f"{unrelated} {stack}\n")
        for root in (self.repo, linked):
            with self.assertRaisesRegex(ValueError, "grafts"):
                check(unrelated, root)
        graft.unlink()
        git(self.repo, "checkout", "-q", "--detach", child)
        check(child)
        git(self.repo, "branch", "-f", "stack", child)
        with self.assertRaisesRegex(ValueError, "stale tracking"):
            check(child)

    def test_graph_overrides(self):
        for key in ("GIT_GRAFT_FILE", "GIT_COMMON_DIR", "GIT_DIR", "GIT_CONFIG_COUNT",
                    "GIT_REPLACE_REF_BASE", "GIT_OBJECT_DIRECTORY", "GIT_SHALLOW_FILE"):
            with self.subTest(key=key), patch.dict(os.environ, {key: "ignored"}):
                with self.assertRaisesRegex(ValueError, "override"):
                    self.inspect()
        git(self.repo, "config", "remote.origin.uploadpack", "git-upload-pack")
        with self.assertRaisesRegex(ValueError, "override"):
            self.inspect()

    def test_zero_exit_diagnostics(self):
        audit.check_output(0, "0 errors\nUnable to open Android 'build-tools' directory.", engine=True)
        for text in ("Segmentation fault (core dumped)", "Aborted (core dumped)", "SIGSEGV",
                     "ERROR: different", "SCRIPT ERROR: invalid call", "Caught signal 11"):
            with self.subTest(text=text), self.assertRaises(ValueError):
                audit.check_output(0, "passed\n" + text, "passed", True)

    def test_timeout_group(self):
        run = audit.supervised

        def resistant(cmd, build, log):
            self.assertEqual(cmd[1], "--kill-after=2s")
            command = 'trap "" TERM; sleep 30 & echo $$ $!; wait'
            return run([*cmd[:2], "0.5s", "bash", "-c", command], build, log)

        def fixture(info):
            info.update(system="Linux", arch="x86_64",
                        files={f"{d}/{k}": v for d in ("native", "godot")
                               for k, v in audit.manifest(ROOT / d).items()},
                        tools={name: {"path": str(Path(shutil.which(name)).resolve()),
                                      "sha256": digest(shutil.which(name))} for name in ("g++", "timeout")})

        start = time.monotonic()
        with patch.object(audit, "preflight", fixture), patch.object(audit, "require"), \
                patch.object(audit, "supervised", resistant), self.assertRaisesRegex(ValueError, "exit"):
            audit.audit(self.root)
        elapsed = time.monotonic() - start
        self.assertLess(elapsed, 5)
        checks = json.loads((self.root / "run.json").read_text())["checks"]
        self.assertEqual(checks["compile"]["status"], "FAIL")
        self.assertIn(checks["compile"]["exit"], (-9, 137))
        self.assertEqual(checks["archive"]["status"], "BLOCKED")
        pids = (self.root / "build/compile.log").read_text().split()
        self.assertEqual(len(pids), 2)
        for pid in pids:
            status = Path("/proc") / pid / "stat"
            self.assertFalse(status.exists(), f"unreaped child {pid}")
        print(f"TERM-resistant group stopped after {elapsed:.2f}s")

    def test_partial_setup(self):
        script = (ROOT / "scripts/cloud-setup.sh").read_text()
        guard = script[script.index("check_fresh_outputs()"):script.index("prepare_builds()")]
        main = script[script.index("main() {"):]
        probe = guard + '\nREPO_ROOT=$1; CACHE_ROOT=$1/cache; BIN_ROOT=$1/bin; shift\n' + main
        command = ["bash", "-eu", "-c", probe, "fixture", self.root]
        # No installer function is defined in this synthetic shell.
        subprocess.run(["bash", "-eu", "-c", guard + 'REPO_ROOT=$1; check_fresh_outputs',
                        "fixture", self.root], check=True)
        partial = self.root / "build/cloud-linux"
        partial.mkdir(parents=True)
        sentinel = partial / "keep"
        sentinel.write_bytes(b"review-keep")
        self.assertEqual(subprocess.run(command, capture_output=True).returncode, 4)
        self.assertFalse((self.root / "cache").exists())
        self.assertEqual(sentinel.read_bytes(), b"review-keep")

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
