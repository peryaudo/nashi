#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/long-run, run by `make check` through test_merge_request.py.

What is tested is what the top of the script says: a start returns at once, a wait returns within
its seconds while the command goes on and says so, the end of a run gives its exit status and its
output, a second start of a live run is refused, and a run that was killed is reported as killed.
Each agent definition that may wait for a long command must name the script.
"""
import glob
import json
import os
import re
import select
import signal
import subprocess
import sys
import tempfile
import time
import unittest
from contextlib import contextmanager
from pathlib import Path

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


# Adopt the detached wrapper as agent-run does (ADR-0136). Leave it unreaped
# until the test closes stdin, then kill and reap any remaining descendants.
SUBREAPER = """
import ctypes
import json
import os
import signal
import subprocess
import sys
import time
from pathlib import Path

libc = ctypes.CDLL(None, use_errno=True)
PR_SET_CHILD_SUBREAPER = 36
if libc.prctl(PR_SET_CHILD_SUBREAPER, 1, 0, 0, 0) != 0:
    raise OSError(ctypes.get_errno(), "PR_SET_CHILD_SUBREAPER")

try:
    started = subprocess.run(sys.argv[1:], capture_output=True, text=True, timeout=4)
    print(json.dumps([started.returncode, started.stdout, started.stderr]), flush=True)
    sys.stdin.read()
finally:
    owned = Path(f"/proc/self/task/{os.getpid()}/children")
    deadline = time.monotonic() + 4
    while time.monotonic() < deadline:
        for pid in owned.read_text().split():
            try:
                os.kill(int(pid), signal.SIGKILL)
            except ProcessLookupError:
                pass
        try:
            pid, _ = os.waitpid(-1, os.WNOHANG)
        except ChildProcessError:
            break
        if pid == 0:
            time.sleep(0.01)
    else:
        raise RuntimeError("subreaper still has children")
"""


class LongRunZombieTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.repo = Path(tmp.name)
        self.run_dir = self.repo / ".harness/long-run/zombie"
        subprocess.run(["git", "init", "-q", self.repo], check=True, timeout=4)

    def stop_subreaper(self, process):
        try:
            _, stderr = process.communicate(timeout=9)
        except subprocess.TimeoutExpired:
            process.kill()
            process.communicate(timeout=4)
            raise
        self.assertEqual(process.returncode, 0, stderr)

    def start(self, *command):
        process = subprocess.Popen(
            [sys.executable, "-c", SUBREAPER, LONG_RUN, "start", "zombie", *command],
            cwd=self.repo, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=subprocess.PIPE, text=True,
        )
        self.addCleanup(self.stop_subreaper, process)
        ready, _, _ = select.select([process.stdout], [], [], 5)
        self.assertTrue(ready, "long-run start did not respond")
        response = process.stdout.readline()
        self.assertTrue(response, "subreaper exited before reporting the start result")
        self.assertEqual(json.loads(response), [0, "start=ok\n", ""])
        return int((self.run_dir / "pid").read_text())

    def start_gated(self, output, status):
        # Keep the command alive until start has returned and left its wrapper
        # to the subreaper.
        (self.repo / "release").unlink(missing_ok=True)
        return self.start(
            "bash", "-c", 'until [ -f release ]; do sleep 0.05; done; echo "$1"; exit "$2"',
            "gated", output, str(status),
        )

    def release(self):
        (self.repo / "release").touch()

    def process_state(self, pid):
        for line in Path(f"/proc/{pid}/status").read_text().splitlines():
            if line.startswith("State:"):
                return line.split()[1]
        self.fail(f"/proc/{pid}/status has no State field")

    def await_zombie(self, pid):
        deadline = time.monotonic() + 4
        while time.monotonic() < deadline:
            if self.process_state(pid) == "Z":
                return
            time.sleep(0.01)
        self.fail(f"run {pid} did not become a zombie")

    @contextmanager
    def waiter(self):
        with subprocess.Popen(
            [LONG_RUN, "wait", "zombie", "8"], cwd=self.repo,
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, start_new_session=True,
        ) as process:
            try:
                yield process
            finally:
                try:
                    # Let wait collect its own children even when the timing assertion fails.
                    process.communicate(timeout=10)
                except subprocess.TimeoutExpired:
                    os.killpg(process.pid, signal.SIGKILL)
                    process.communicate(timeout=4)
                    raise

    def assert_wait_result(self, process, expected):
        try:
            stdout, stderr = process.communicate(timeout=4)
        except subprocess.TimeoutExpired:
            self.fail("long-run wait failed to report an ended run within four seconds")
        self.assertEqual((process.returncode, stdout, stderr), (0, expected, ""))

    def wait_for_run(self, expected):
        with self.waiter() as process:
            self.assert_wait_result(process, expected)

    def test_wait_returns_status_and_output_for_an_unreaped_zombie(self):
        pid = self.start_gated("finished", 7)
        self.release()
        self.await_zombie(pid)
        self.wait_for_run("state=exited\nexit=7\nfinished\n")
        self.assertEqual(self.process_state(pid), "Z")

    def test_wait_started_during_a_run_returns_promptly_after_it_ends(self):
        pid = self.start_gated("released", 9)
        with self.waiter() as process:
            with self.assertRaises(subprocess.TimeoutExpired):
                process.communicate(timeout=0.25)
            self.assertNotEqual(self.process_state(pid), "Z")
            self.release()
            self.assert_wait_result(process, "state=exited\nexit=9\nreleased\n")
        self.await_zombie(pid)

    def test_wait_reports_a_killed_unreaped_run_without_an_exit_file(self):
        pid = self.start("sleep", "60")
        os.kill(pid, signal.SIGKILL)
        self.await_zombie(pid)
        self.assertFalse((self.run_dir / "exit").exists())
        self.wait_for_run("state=exited\nexit=killed\n")
        self.assertEqual(self.process_state(pid), "Z")

    def test_start_reuses_a_name_while_the_old_run_is_a_zombie(self):
        old_pid = self.start_gated("old", 7)
        self.release()
        self.await_zombie(old_pid)
        new_pid = self.start_gated("new", 0)
        self.release()
        self.assertNotEqual(new_pid, old_pid)
        self.assertEqual(self.process_state(old_pid), "Z")
        self.await_zombie(new_pid)
        self.wait_for_run("state=exited\nexit=0\nnew\n")


if __name__ == "__main__":
    unittest.main()
