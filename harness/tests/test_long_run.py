#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/long-run, run by `make check` through test_merge_request.py.

What is tested is what the top of the script says: a start returns at once, a wait returns within
its seconds while the command goes on and says so, the end of a run gives its exit status and its
output, a second start of a live run is refused, and a run that was killed is reported as killed.
Each agent definition that may wait for a long command must name the script.
"""
import glob
import os
import re
import subprocess
import tempfile
import time
import unittest

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LONG_RUN = os.path.join(HARNESS, "long-run")
AGENTS = os.path.join(os.path.dirname(HARNESS), ".claude", "agents")


class LongRunTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.repo = os.path.realpath(self.tmp.name)
        subprocess.run(["git", "init", "-q", self.repo], check=True)

    def run_it(self, *argv):
        return subprocess.run([LONG_RUN, *argv], cwd=self.repo, capture_output=True, text=True, timeout=60)

    def test_a_run_is_started_waited_for_and_read(self):
        began = time.time()
        started = self.run_it("start", "a", "bash", "-c", "echo one; echo two >&2; sleep 2; exit 7")
        self.assertEqual(started.stdout, "start=ok\n")
        self.assertLess(time.time() - began, 1.5)
        self.assertEqual(self.run_it("wait", "a", "1").stdout, "state=running\n")
        second = self.run_it("start", "a", "true")
        self.assertEqual((second.returncode, second.stdout), (3, "start=busy\n"))
        done = self.run_it("wait", "a", "30")
        self.assertEqual(done.stdout, "state=exited\nexit=7\none\ntwo\n")
        self.assertEqual(self.run_it("show", "a").stdout, "one\ntwo\n")
        self.assertEqual(self.run_it("path", "a").stdout.strip(), self.repo + "/.harness/long-run/a/out")

    def test_a_name_is_free_again_after_its_run_and_the_old_result_is_gone(self):
        self.run_it("start", "a", "bash", "-c", "echo old; exit 1")
        self.assertIn("exit=1", self.run_it("wait", "a", "30").stdout)
        self.assertEqual(self.run_it("start", "a", "echo", "new").stdout, "start=ok\n")
        self.assertEqual(self.run_it("wait", "a", "30").stdout, "state=exited\nexit=0\nnew\n")

    def test_a_killed_run_is_reported_as_killed(self):
        self.run_it("start", "k", "sleep", "60")
        with open(os.path.join(self.repo, ".harness/long-run/k/pid")) as f:
            os.kill(int(f.read()), 9)
        self.assertEqual(self.run_it("wait", "k", "30").stdout, "state=exited\nexit=killed\n")

    def write_script(self, relpath, body):
        path = os.path.join(self.repo, relpath)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write("#!/usr/bin/env bash\n" + body)
        os.chmod(path, 0o755)

    def run_in(self, subdir, *argv):
        cwd = os.path.join(self.repo, subdir)
        os.makedirs(cwd, exist_ok=True)
        return subprocess.run([LONG_RUN, *argv], cwd=cwd, capture_output=True, text=True, timeout=60)

    def test_a_command_as_words_and_as_one_string_give_the_same_run(self):
        # The runners have sent the RUN: line both ways; a relative path and arguments must survive either.
        self.write_script("harness/args", 'printf "<%s>" "$@"; echo; pwd; exit 5\n')
        sub = ".worktrees/x"
        words = self.run_in(sub, "start", "w", "../../harness/args", "one", "two three")
        self.assertEqual(words.stdout, "start=ok\n")
        line = self.run_in(sub, "start", "l", "../../harness/args one 'two three'")
        self.assertEqual(line.stdout, "start=ok\n")
        expected = "state=exited\nexit=5\n<one><two three>\n%s/%s\n" % (self.repo, sub)
        self.assertEqual(self.run_in(sub, "wait", "w", "30").stdout, expected)
        self.assertEqual(self.run_in(sub, "wait", "l", "30").stdout, expected)

    def test_one_word_that_names_a_file_with_a_space_runs_that_file(self):
        self.write_script("my tool", "echo ran $#\n")
        self.assertEqual(self.run_it("start", "f", "./my tool").stdout, "start=ok\n")
        self.assertEqual(self.run_it("wait", "f", "30").stdout, "state=exited\nexit=0\nran 0\n")

    def test_bad_requests_are_refused(self):
        self.assertEqual(self.run_it("start", "a/b", "true").returncode, 2)
        self.assertEqual(self.run_it("wait", "none").returncode, 2)
        self.assertEqual(self.run_it("show", "none").returncode, 2)
        self.assertEqual(self.run_it("start", "a").returncode, 2)

    def test_the_runner_names_the_script_and_a_wait_stays_inside_a_tool_call(self):
        # Only the runner runs long commands; every other role is told to keep its calls under four minutes.
        for path in sorted(glob.glob(os.path.join(AGENTS, "nashi-*.md"))):
            with open(path) as f:
                text = f.read()
            if os.path.basename(path) == "nashi-runner.md":
                self.assertIn("harness/long-run start", text)
                self.assertIn("harness/long-run wait", text)
            if os.path.basename(path) != "nashi-supervisor.md":
                self.assertIn("four minutes", text, path)
        with open(os.path.join(HARNESS, "long-run")) as f:
            script = f.read()
        wait = int(re.search(r'seconds="\$\{1:-([0-9]+)\}"', script).group(1))
        self.assertIn('[ "$seconds" -le %d ] || seconds=%d' % (wait, wait), script)
        self.assertLess(wait + 30, 4 * 60, "a wait lasts so long that the call outlasts four minutes")

if __name__ == "__main__":
    unittest.main()
