#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""harness/commit-main and harness/land meet another git process's index.lock (harness/root_index.py).

The landings are the real harness/land in the scratch repository of test_land_builds.
"""
import importlib.util
from importlib.machinery import SourceFileLoader
import os
from pathlib import Path
import select
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "harness"), str(ROOT / "harness/tests")]
from hang_limit import HANG_LIMIT
import test_land_builds as scratch

# Put before git on PATH: notes the subcommand of each git command, then runs git.
SPY = """#!/bin/sh
for word in "$@"; do
    case "$word" in add|commit|merge) echo "$word" >> "$SPY_LOG"; break ;; rev-parse|diff|ls-files|status) break ;; esac
done
exec "$REAL_GIT" "$@"
"""


class LockCase:
    """What the cases of both commands share; `self.root` is the repository."""

    def lock(self):
        path = self.root / ".git/index.lock"
        path.write_bytes(b"held")
        return path

    def spy(self, env):
        scratch_dir = tempfile.TemporaryDirectory()
        self.addCleanup(scratch_dir.cleanup)
        directory = Path(scratch_dir.name)
        (directory / "git").write_text(SPY)
        (directory / "git").chmod(0o755)
        self.log = directory / "log"
        self.log.write_text("")
        return dict(env, PATH=f"{directory}{os.pathsep}{env['PATH']}", REAL_GIT=shutil.which("git"),
                    SPY_LOG=str(self.log))

    def gone_after_two_seconds(self, command, env):
        """Runs `command` against a lock that is removed two seconds after the command says it waits."""
        lock = self.lock()
        process = subprocess.Popen(command, cwd=self.root, env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        self.addCleanup(process.kill)
        said, deadline = b"", time.monotonic() + HANG_LIMIT
        while b"root_index: waiting for " not in said:
            self.assertTrue(select.select([process.stderr], [], [], max(0, deadline - time.monotonic()))[0], said)
            read = os.read(process.stderr.fileno(), 4096)
            self.assertTrue(read, said)
            said += read
        began = time.monotonic()
        time.sleep(2)
        self.assertIsNone(process.poll())
        lock.unlink()
        out, errors = process.communicate(timeout=HANG_LIMIT)
        self.assertGreaterEqual(time.monotonic() - began, 2)
        return process.returncode, out.decode(), (said + errors).decode()

    def stays(self, command, env):
        """Runs `command` against a lock that stays, held open by one process beside a git command in the root."""
        lock = self.lock()
        holder = subprocess.Popen([sys.executable, "-c",
                                   "import sys, time; f = open(sys.argv[1]); print(flush=True); time.sleep(600)",
                                   str(lock)], stdout=subprocess.PIPE)
        runner = subprocess.Popen(["git", "cat-file", "--batch"], cwd=self.root, stdin=subprocess.PIPE,
                                  stdout=subprocess.PIPE)
        for process in (holder, runner):
            self.addCleanup(process.communicate, timeout=HANG_LIMIT)
            self.addCleanup(process.kill)
        holder.stdout.readline()
        runner.stdin.write(b"HEAD\n")
        runner.stdin.flush()
        runner.stdout.readline()
        done = subprocess.run(command, cwd=self.root, env=dict(env, NASHI_INDEX_LOCK_WAIT_S="1"),
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertNotEqual(done.returncode, 0)
        self.assertEqual(lock.read_bytes(), b"held")
        self.assertIn(f"git's index lock {lock.resolve()} was there after ", done.stderr)
        self.assertRegex(done.stderr, r"; its age is \d+ s\n")
        self.assertRegex(done.stderr, rf"process {holder.pid} \(has it open\): \S*python")
        self.assertIn(f"process {runner.pid} (runs git in the root): git cat-file --batch\n", done.stderr)
        return done


class CommitMainTests(LockCase, unittest.TestCase):
    git = scratch.LandBuildsTests.git
    write = scratch.LandBuildsTests.write
    command = ["harness/commit-main", "file", "-m", "change"]

    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        for path in ("harness/commit-main", "harness/root_index.py"):
            (self.root / path).parent.mkdir(exist_ok=True)
            shutil.copy2(ROOT / path, self.root / path)
        self.write(".gitignore", "__pycache__/\n")
        for path in ("file", "other", "README.md", "BACKLOG.md"):
            self.write(path, "base\n")
        self.write("tools/readme-status", "")
        self.env = {key: value for key, value in os.environ.items()
                    if key not in ("GIT_OPTIONAL_LOCKS", "NASHI_INDEX_LOCK_WAIT_S")}
        self.git("init", "-qb", "main")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.invalid")
        self.git("add", ".")
        self.git("commit", "-qm", "base")
        self.write("file", "changed\n")

    def count(self):
        return int(self.git("rev-list", "--count", "HEAD"))

    def test_a_lock_that_goes_after_two_seconds_delays_the_commit(self):
        code, _, errors = self.gone_after_two_seconds(self.command, self.env)
        self.assertEqual(code, 0, errors)
        self.assertEqual(self.git("show", "HEAD:file"), "changed\n")
        self.assertEqual(self.count(), 2)

    def test_a_lock_that_stays_fails_with_its_age_and_holders(self):
        self.stays(self.command, self.env)
        self.assertEqual(self.count(), 1)

    def test_a_lock_nobody_holds_says_that_none_was_found(self):
        lock = self.lock()
        done = subprocess.run(self.command, cwd=self.root, env=dict(self.env, NASHI_INDEX_LOCK_WAIT_S="0"),
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 128, done.stderr)
        self.assertIn("no process that has it open or runs git in the root was found", done.stderr)
        self.assertTrue(lock.exists())

    def test_a_limit_that_is_no_number_of_seconds_is_refused(self):
        for value in ("nan", "inf", "-1", "61", "soon"):
            done = subprocess.run(self.command, cwd=self.root, env=dict(self.env, NASHI_INDEX_LOCK_WAIT_S=value),
                                  capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(done.returncode, 1, value)
            self.assertIn("NASHI_INDEX_LOCK_WAIT_S is not a number of seconds", done.stderr)
        self.assertEqual(self.count(), 1)

    def test_another_git_error_is_not_repeated(self):
        self.write(".git/hooks/pre-commit", "#!/bin/sh\necho hook refuses >&2\nexit 1\n")
        (self.root / ".git/hooks/pre-commit").chmod(0o755)
        done = subprocess.run(self.command, cwd=self.root, env=self.spy(self.env), capture_output=True,
                              text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 1, done.stderr)
        self.assertEqual(done.stderr, "hook refuses\n")
        self.assertEqual(self.log.read_text().split(), ["add", "commit"])

    def test_a_head_that_moved_while_the_index_was_locked_is_not_committed_on(self):
        lock = self.lock()
        process = subprocess.Popen(self.command, cwd=self.root, env=self.env, stderr=subprocess.PIPE, text=True)
        self.addCleanup(process.kill)
        self.assertIn("root_index: waiting for ", process.stderr.readline())
        moved = self.git("commit-tree", "HEAD^{tree}", "-p", "HEAD", "-m", "another").strip()
        self.git("update-ref", "refs/heads/main", moved)
        lock.unlink()
        errors = process.communicate(timeout=HANG_LIMIT)[1]
        self.assertEqual(process.returncode, 128, errors)
        self.assertIn("not tried again", errors)
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), moved)

    def test_its_reads_leave_the_index_as_it_is(self):
        # Files whose times alone changed, which a status or a diff would note in the index.
        time.sleep(1.1)
        for path in ("README.md", "other"):
            os.utime(self.root / path)
        self.write("dirty", "outside the given paths\n")
        self.write("BACKLOG.md", "changed\n")
        index = (self.root / ".git/index").read_bytes()
        done = subprocess.run(["harness/commit-main", "BACKLOG.md", "-m", "plan"], cwd=self.root, env=self.env,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertIn("dirty outside the given paths", done.stderr)
        self.assertEqual((self.root / ".git/index").read_bytes(), index)


class LandTests(LockCase, unittest.TestCase):
    git = scratch.LandBuildsTests.git
    write = scratch.LandBuildsTests.write
    item = scratch.LandBuildsTests.item
    on_main = scratch.LandBuildsTests.on_main
    command = ["harness/land", "Demo/First"]

    def setUp(self):
        scratch.LandBuildsTests.setUp(self)
        self.env.pop("GIT_OPTIONAL_LOCKS", None)
        self.env.pop("NASHI_INDEX_LOCK_WAIT_S", None)
        self.item("First", "notes/first", "first\n")

    def test_a_lock_that_goes_after_two_seconds_delays_the_merge(self):
        code, out, errors = self.gone_after_two_seconds(self.command, self.env)
        self.assertEqual(code, 0, (out, errors))
        self.assertIn('"status": "merged"', out)
        self.assertIn("notes/first", self.on_main())

    def test_a_lock_that_stays_fails_with_its_age_and_holders(self):
        done = self.stays(self.command, self.env)
        self.assertIn("land: git merge -q --ff-only item/Demo_First: ", done.stderr)
        self.assertNotIn("notes/first", self.on_main())

    def test_another_git_error_is_not_repeated(self):
        (self.root / ".git/refs/heads/main.lock").write_bytes(b"")
        done = subprocess.run(self.command, cwd=self.root, env=self.spy(self.env), capture_output=True,
                              text=True, timeout=HANG_LIMIT)
        self.assertNotEqual(done.returncode, 0)
        self.assertIn("land: git merge -q --ff-only item/Demo_First: ", done.stderr)
        self.assertNotIn("root_index:", done.stderr)
        self.assertEqual(self.log.read_text().split().count("merge"), 1)

    def test_its_status_of_the_root_leaves_the_index_as_it_is(self):
        loader = SourceFileLoader("land_of_lock", str(ROOT / "harness/land"))
        land = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        loader.exec_module(land)
        time.sleep(1.1)
        os.utime(self.root / "Sources/base.swift")
        index = (self.root / ".git/index").read_bytes()
        inherited = os.environ.pop("GIT_OPTIONAL_LOCKS", None)
        try:
            land.git(str(self.root), "status", "--porcelain")
        finally:
            if inherited is not None:
                os.environ["GIT_OPTIONAL_LOCKS"] = inherited
        self.assertEqual((self.root / ".git/index").read_bytes(), index)


if __name__ == "__main__":
    unittest.main()
