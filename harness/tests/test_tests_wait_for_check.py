#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The tools that take a lock `make check` holds while tests run refuse their worktree under the
mark of its tests (harness/checkout_env.py, ADR-0345), and run elsewhere."""
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "harness"))
from checkout_env import TESTS_OF, tests_env
from hang_limit import HANG_LIMIT

# The command and the lock its refusal names.
LOCKING = ((["tools/conform"], "runner.lock"), (["tools/conform", "--selftest"], "runner.lock"),
           (["tools/conform", "--ratchet"], "runner.lock"),
           (["tools/conform", "--retract-chance-passes", "--holdout", "--adr", "56"], "runner.lock"),
           (["tools/conform", "--changed", "Foundation"], "runner.lock"), (["tools/conform", "--same-as-serial"], "runner.lock"),
           (["tools/conform", "--regressions"], "runner.lock"), (["tools/conform", "--fuzz", "Foundation", "--check"], "runner.lock"), (["tools/build"], "build.lock"),
           (["tools/build", "--test"], "build.lock"), (["tools/check"], "build.lock"),
           (["tools/check", "--records"], "build.lock"), (["tools/seed-sweep"], "runner.lock"))
QUIET = (["tools/conform", "--help"], ["tools/build", "--help"], ["tools/check", "--help"], ["tools/seed-sweep", "--help"],
         ["tools/check", "--flaky-commands"])


def run(command, env, cwd=ROOT):
    return subprocess.run([sys.executable, "-B", str(ROOT / command[0]), *command[1:]], cwd=cwd, env=env,
                          stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=HANG_LIMIT)


class Refusal(unittest.TestCase):
    def test_each_locking_tool_refuses_the_marked_worktree_whether_or_not_the_lock_is_held(self):
        env = tests_env(ROOT)
        for command, lock in LOCKING:
            with self.subTest(command=command):
                done = run(command, env)
                self.assertEqual((done.returncode, done.stdout), (2, ""), done.stderr)
                self.assertTrue(done.stderr.startswith(f"{command[0]}: refused: "), done.stderr)
                for part in (lock, str(ROOT), "directory of the test's own", "another root", TESTS_OF):
                    self.assertIn(part, done.stderr)

    def test_help_and_queries_stay_allowed(self):
        for command in QUIET:
            with self.subTest(command=command):
                done = run(command, tests_env(ROOT))
                self.assertEqual(done.returncode, 0, done.stderr)
                self.assertNotIn("refused", done.stderr)

    def test_the_mark_of_another_worktree_does_not_refuse(self):
        with tempfile.TemporaryDirectory() as other:
            # tools/build takes no lock before it has read a command line it refuses.
            done = run(["tools/build", "--slot", "1"], tests_env(other, {"PATH": os.environ["PATH"], "HOME": os.environ["HOME"]}))
            self.assertNotIn("refused", done.stderr)
            self.assertIn("--slot <n> goes with --stage", done.stderr)

    def test_another_root_runs_under_the_mark(self):
        with tempfile.TemporaryDirectory() as other:
            # An empty tree: the run gets as far as the judge, which finds no conformance directory.
            done = run(["tools/conform", "--root", other, "--no-write"], tests_env(ROOT))
            self.assertNotIn("refused", done.stderr)
            self.assertTrue(done.stderr.startswith("conform: "), done.stderr)
            self.assertIn("conformance", done.stderr)

    def test_a_scratch_copy_of_the_tool_is_allowed_and_a_link_to_the_worktree_is_not(self):
        with tempfile.TemporaryDirectory() as scratch:
            tool = Path(scratch, "tools", "check")
            tool.parent.mkdir()
            shutil.copy2(ROOT / "tools/check", tool)
            shutil.copytree(ROOT / "harness", Path(scratch, "harness"), ignore=shutil.ignore_patterns("tests", "state"))
            done = subprocess.run([sys.executable, "-B", str(tool), "--help"], env=tests_env(ROOT), capture_output=True,
                                  text=True, timeout=HANG_LIMIT)
            self.assertEqual(done.returncode, 0, done.stderr)
            link = Path(scratch, "link")
            link.symlink_to(ROOT, target_is_directory=True)
            done = run(["tools/conform", "--root", str(link), "--no-write"], tests_env(ROOT))
            self.assertEqual(done.returncode, 2, done.stderr)
            self.assertIn("refused", done.stderr)

    def test_marks_of_nested_runs_are_all_kept(self):
        with tempfile.TemporaryDirectory() as inner:
            env = tests_env(inner, tests_env(ROOT, {}))
            self.assertEqual(env[TESTS_OF].split("\n"), [str(ROOT), os.path.realpath(inner)])
            self.assertEqual(tests_env(ROOT, env), env)


class Runners(unittest.TestCase):
    def test_check_marks_its_self_tests_and_not_the_tools_that_take_the_locks(self):
        check = runpy.run_path(str(ROOT / "tools/check"))
        seen = {}

        def spy(argv, **options):
            seen[argv[-1]] = (options["env"] or {}).get(TESTS_OF, "").split("\n")
            return subprocess.CompletedProcess(argv, 0, "")

        commands = [*check["TOOL_TESTS"], *check["TOOLCHAIN_TESTS"], check["FUZZ_TESTS"], "tools/hook-test",
                    check["SUITES"], check["BUILD"], "tools/conform --changed Foundation"]
        clean = {name: value for name, value in os.environ.items() if name != TESTS_OF}
        with mock.patch.dict(os.environ, clean, clear=True), mock.patch.object(check["subprocess"], "run", spy):
            for command in commands:
                check["step"](command)
        unmarked = {command for command, roots in seen.items() if str(ROOT) not in roots}
        self.assertEqual(unmarked, {"tools/conform --selftest", check["SUITES"], check["BUILD"], "tools/conform --changed Foundation"})
        self.assertEqual(set(seen), set(commands))

    def test_a_test_of_the_build_tests_that_starts_conform_fails_in_seconds(self):
        # run_tests.py marks its own processes: nothing is set here.
        env = {name: value for name, value in os.environ.items() if name != TESTS_OF}
        done = run(["Tests/NashiBuildTests/run_tests.py", "--only",
                    "test_worktree_locks.WorktreeLockTests.test_starting_conform_of_the_worktree_fails_in_seconds"], env)
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertIn("Ran 1 test", done.stderr)


if __name__ == "__main__":
    unittest.main()
