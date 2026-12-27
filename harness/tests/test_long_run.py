#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/long-run, run by `make check` through test_merge_request.py.

What is tested is what the top of the script says: a start returns at once, a wait returns within
its seconds while the command goes on and says so, the end of a run gives its exit status and its
output, a second start of a live run is refused, and a run that was killed is reported as killed.
Each agent definition that may wait for a long command must name the script.
"""
import errno
import fcntl
import functools
import glob
import json
import os
import re
import runpy
import select
import shlex
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time
import unittest
from contextlib import contextmanager
from pathlib import Path
from unittest.mock import patch

from flow_steps import Steps

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT
import held_at_sign

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LONG_RUN = os.path.join(HARNESS, "long-run")
AGENTS = os.path.join(os.path.dirname(HARNESS), ".claude", "agents")
CLIENT = os.path.join(HARNESS, "long_run_client.py")
REQUEST_LIMIT = 128 * 1024  # Protocol v1 in harness/agent-step.md.
# A landing runs these tests with the dispatcher's own state directory in the environment. A usage
# limit the tests play must not be written there: it would hold every item.
os.environ.pop("NASHI_STATE_DIR", None)


def command_shapes(cwd):
    script = Path(cwd, "local script")
    script.write_text('#!/bin/sh\nprintf "script: %s\\n" "$0"\nexit 19\n')
    script.chmod(0o755)
    shell_line = 'printf "shell: %s\\n" "$0"; exit 23 #'
    missing = "./" + "x" * 298
    too_long = f"state=exited\nexit=126\nlong-run: [Errno {errno.ENAMETOOLONG}] "
    too_long += f"{os.strerror(errno.ENAMETOOLONG)}: {missing!r}\n"
    return [
        (f"shell-{size}", [shell_line.ljust(size, "x")], "state=exited\nexit=23\nshell: bash\n")
        for size in (300, 5000)
    ] + [
        ("single", [missing], too_long),
        ("script", ["./local script"], "state=exited\nexit=19\nscript: ./local script\n"),
        ("argv", [missing, "two words", "third"], too_long),
    ]

FAKE_CODEX = """#!/usr/bin/env python3
import ctypes
import json
import os
from pathlib import Path
import select
import shlex
import signal
import subprocess
import sys


def run_with_tree_cleanup(command, **kwargs):
    # Adopt detached descendants when the starting command exits, even after setsid.
    if ctypes.CDLL(None, use_errno=True).prctl(36, 1, 0, 0, 0) == -1:
        error = ctypes.get_errno()
        raise OSError(error, os.strerror(error))
    result = subprocess.run(command, **kwargs)
    children = Path("/proc/thread-self/children")
    while pids := list(map(int, children.read_text().split())):
        for pid in pids:
            os.kill(pid, signal.SIGKILL)
        for pid in pids:
            os.waitpid(pid, 0)
    return result


args = sys.argv[1:]
if args[0] == "sandbox":
    command = args[args.index("--") + 1:]
    if "worker" in command or os.environ["TEST_CASE"] == "command-shapes":
        assert os.environ.get("NASHI_LONG_RUN_SUPERVISED") == "1"
        assert args[args.index("-P") + 1] == "nashi-worker"
        assert Path.cwd() == Path(os.environ["TEST_WORKSPACE"]), Path.cwd()
        Path(os.environ["TEST_REPO"], "sandbox-started-worker").write_text(str(os.getpid()))
    sys.exit(subprocess.run(command).returncode)

mode, case, script, repo = (os.environ[k] for k in
                          ("NASHI_CODEX_SANDBOX", "TEST_CASE", "TEST_LONG_RUN", "TEST_REPO"))
assert ('default_permissions="nashi-worker"' in args) == (mode == "on"), args
assert ("--dangerously-bypass-approvals-and-sandbox" in args) == (mode == "off"), args
assert [args[i + 1] for i, arg in enumerate(args) if arg == "--disable"] == ["code_mode", "code_mode_only"]
prompt = sys.stdin.read()

def run(*argv):
    command = [script, *argv]
    cwd = os.environ["TEST_START_CWD"] if argv[0] == "start" else repo
    launch = run_with_tree_cleanup if (
        argv[0] == "start" and os.environ["TEST_TOOL_CLEANUP"] == "1"
    ) else subprocess.run
    done = launch(command, cwd=cwd, capture_output=True, text=True, check=True, timeout=HANG_LIMIT)
    return done.stdout


def status(name="worker"):
    return run("wait", name, "0")


def await_wrapper(name, release=None):
    # In sandbox mode the broker reaps the sandbox process, which waits for the worker.
    child = (Path(repo, "sandbox-started-worker") if mode == "on"
             else Path(repo, ".harness/long-run", name, "pid"))
    try:
        pidfd = os.pidfd_open(int(child.read_text()))
    except ProcessLookupError:
        # A command that waits for no release may have ended, and been reaped, before this.
        if release is not None:
            raise
        return status(name)
    try:
        if release is not None:
            release.write_text("finish\\n")
        assert select.select([pidfd], [], [], HANG_LIMIT)[0], f"{name} wrapper did not exit"
    finally:
        os.close(pidfd)
    return status(name)


if case == "command-shapes":
    cases = json.loads(Path(repo, "command-shapes.json").read_text())
    for name, argv, expected in cases:
        assert run("start", name, *argv) == "start=ok\\n", name
        observed = await_wrapper(name)
        assert observed == expected, (name, observed)
    assert Path(repo, "sandbox-started-worker").exists() == (mode == "on")
    client = os.environ["TEST_LONG_RUN_CLIENT"]
    # Put the packet exactly at the v1 limit, including cwd and JSON framing.
    line = 'printf "boundary: %s\\\\n" "$0"; exit 29 #'
    limit = int(os.environ["TEST_REQUEST_LIMIT"])
    packet_size = len(json.dumps([repo, "boundary", line]).encode())
    remaining = limit - packet_size
    # Exercise both SDK-path patterns on long text that contains no SDK path.
    line += ("Xcode" * (remaining // 10)).ljust(remaining, "x")
    started = subprocess.run([sys.executable, client, "boundary", line], cwd=repo,
                             capture_output=True, text=True, timeout=HANG_LIMIT)
    assert (started.returncode, started.stdout, started.stderr) == (0, "start=ok\\n", ""), started.stderr
    assert await_wrapper("boundary") == "state=exited\\nexit=29\\nboundary: bash\\n"
    refused = subprocess.run([sys.executable, client, "boundary", line + "x"], cwd=repo,
                             capture_output=True, text=True, timeout=HANG_LIMIT)
    assert (refused.returncode, refused.stdout, refused.stderr) == (
        1, "", f"long-run: broker request failed: start request exceeds the {limit}-byte JSON packet limit\\n")
    answer = "command shapes verified"
elif "resume" in args:
    assert case in ("early", "bounded"), case
    assert "Reaped process results: exit 7." in prompt, prompt
    answer = status()
else:
    release = Path(repo, "release")
    command = f"IFS= read -r release < {shlex.quote(str(release))} && echo finished; exit 7"
    if case == "bounded":
        command = "sleep 8; echo finished; exit 7"  # limit: it has to outlast the leftover bound
    elif case == "subdirectory":
        command = "test -f local-input && touch ../build-output || exit 9; " + command
    elif case == "wait":
        assert f"`{script} start <name>" in prompt, prompt
        assert f"`{script} wait <name>" in prompt, prompt

    assert run("start", "worker", command) == "start=ok\\n"
    sandbox_worker = Path(repo, "sandbox-started-worker")
    assert sandbox_worker.exists() == (mode == "on")
    observed = status()
    if observed != "state=running\\n":
        sys.exit(f"long-run failed across tool calls: {observed.splitlines()!r}")
    if case in ("wait", "subdirectory"):
        answer = await_wrapper("worker", release)
    else:
        answer = "early answer"

Path(args[args.index("-o") + 1]).write_text(answer)
print(json.dumps({"type": "thread.started", "thread_id": "test-session"}))
""".replace("HANG_LIMIT", str(HANG_LIMIT))


WORKER_ON_REAP = r"""
import os
from pathlib import Path
import sys
import time

if Path(sys.argv[0]).name == "agent-run":
    waitpid = os.waitpid

    def worker_on_reap(pid, options):
        result = waitpid(pid, options)
        if pid == -1 and options == os.WNOHANG and result == (0, 0):
            os.waitpid = waitpid
            repo = Path(os.environ["TEST_REPO"])
            (repo / "reaper-saw-live-worker").touch()
            if os.environ["TEST_CASE"] == "deadline":
                # The session has exited and the worker is still blocked on the FIFO.
                # Advance only the broker's clock past its step deadline.
                monotonic = time.monotonic
                cap = int(os.environ["NASHI_AGENT_STEP_CAP_S"])
                time.monotonic = lambda: monotonic() + cap
            else:
                (repo / "release").write_text("finish\n")
        return result

    os.waitpid = worker_on_reap
"""


# harness/agent-run itself, reading the role definitions of the given directory.
AGENT_RUN_WITH_DEFINITIONS = """
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
import os
import sys

script, agents = sys.argv[1:3]
sys.path.insert(0, os.path.dirname(script))
loader = SourceFileLoader("agent_run", script)
module = module_from_spec(spec_from_loader("agent_run", loader))
loader.exec_module(module)
module.AGENTS = agents
sys.argv = [script, *sys.argv[3:]]
sys.exit(module.main())
"""


class LongRunTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.repo = os.path.realpath(self.tmp.name)
        subprocess.run(["git", "init", "-q", self.repo], check=True)

    def run_it(self, *argv, env=None):
        return subprocess.run([LONG_RUN, *argv], cwd=self.repo, capture_output=True, text=True,
                              timeout=HANG_LIMIT, env=env)

    def test_command_shapes_without_broker(self):
        env = dict(os.environ)
        env.pop("NASHI_LONG_RUN_SOCKET", None)
        env.pop("NASHI_LONG_RUN_SUPERVISED", None)
        for name, argv, expected in command_shapes(self.repo):
            with self.subTest(name=name):
                started = self.run_it("start", name, *argv, env=env)
                self.assertEqual((started.returncode, started.stdout, started.stderr),
                                 (0, "start=ok\n", ""))
                waited = self.wait_exited(name, env=env)
                self.assertEqual((waited.returncode, waited.stdout, waited.stderr),
                                 (0, expected, ""))

    def test_a_run_is_started_waited_for_and_read(self):
        release = Path(self.repo, "release")
        os.mkfifo(release)
        started = self.run_it("start", "a", "bash", "-c",
                              "echo one; echo two >&2; read -r release < release; exit 7")
        self.assertEqual((started.returncode, started.stdout), (0, "start=ok\n"))
        self.assertEqual(self.run_it("wait", "a", "1").stdout, "state=running\n")  # limit: runs out while the run goes on
        second = self.run_it("start", "a", "true")
        self.assertEqual((second.returncode, second.stdout), (3, "start=busy\n"))
        release.write_text("finish\n")
        done = self.wait_exited("a")
        self.assertEqual(done.stdout, "state=exited\nexit=7\none\ntwo\n")
        self.assertEqual(self.run_it("show", "a").stdout, "one\ntwo\n")
        self.assertEqual(self.run_it("path", "a").stdout.strip(), self.repo + "/.harness/long-run/a/out")

    def test_a_name_is_free_again_after_its_run_and_the_old_result_is_gone(self):
        self.run_it("start", "a", "bash", "-c", "echo old; exit 1")
        self.assertIn("exit=1", self.wait_exited("a").stdout)
        self.assertEqual(self.run_it("start", "a", "echo", "new").stdout, "start=ok\n")
        self.assertEqual(self.wait_exited("a").stdout, "state=exited\nexit=0\nnew\n")

    def test_a_name_is_free_while_the_worker_of_an_ended_run_still_leaves(self):
        self.run_it("start", "a", "true")
        self.assertIn("exit=0", self.wait_exited("a").stdout)
        run = Path(self.repo, ".harness", "long-run", "a")
        with open(run / "lock") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            released = threading.Timer(1, fcntl.flock, (lock, fcntl.LOCK_UN))
            released.start()
            try:
                self.assertEqual(self.run_it("start", "a", "echo", "new").stdout, "start=ok\n")
            finally:
                released.join()
            self.assertEqual(self.wait_exited("a").stdout, "state=exited\nexit=0\nnew\n")
            # Without a published end the holder of the lock is a live run.
            fcntl.flock(lock, fcntl.LOCK_EX)
            (run / "exit").unlink()
            busy = self.run_it("start", "a", "true")
            self.assertEqual((busy.returncode, busy.stdout), (3, "start=busy\n"))

    def test_a_killed_run_is_reported_as_killed(self):
        self.run_it("start", "k", "sleep", str(HANG_LIMIT))
        with open(os.path.join(self.repo, ".harness/long-run/k/pid")) as f:
            os.kill(int(f.read()), 9)
        self.assertEqual(self.wait_exited("k").stdout, "state=exited\nexit=killed\n")

    def test_an_unrelated_live_pid_does_not_keep_a_run_alive(self):
        started = self.run_it("start", "stale", "true")
        self.assertEqual((started.returncode, started.stdout), (0, "start=ok\n"))
        done = self.wait_exited("stale")
        self.assertEqual((done.returncode, done.stdout), (0, "state=exited\nexit=0\n"))
        run = Path(self.repo, ".harness", "long-run", "stale")
        (run / "exit").unlink()
        (run / "pid").write_text(f"{os.getpid()}\n")
        result = self.wait_exited("stale")
        self.assertEqual((result.returncode, result.stdout), (0, "state=exited\nexit=killed\n"))

    def wait_exited(self, name, run=None, **options):
        """What `long-run wait` says once the run is no longer going on; one wait of it is
        bounded below HANG_LIMIT, so it is asked again while it says the run goes on."""
        deadline = time.monotonic() + HANG_LIMIT
        while True:
            done = (run or self.run_it)("wait", name, **options)
            if done.stdout != "state=running\n" or time.monotonic() >= deadline:
                return done

    def write_script(self, relpath, body):
        path = os.path.join(self.repo, relpath)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write("#!/usr/bin/env bash\n" + body)
        os.chmod(path, 0o755)

    def run_in(self, subdir, *argv):
        cwd = os.path.join(self.repo, subdir)
        os.makedirs(cwd, exist_ok=True)
        return subprocess.run([LONG_RUN, *argv], cwd=cwd, capture_output=True, text=True, timeout=HANG_LIMIT)

    def test_a_command_as_words_and_as_one_string_give_the_same_run(self):
        # The runners have sent the RUN: line both ways; a relative path and arguments must survive either.
        self.write_script("harness/args", 'printf "<%s>" "$@"; echo; pwd; exit 5\n')
        sub = ".worktrees/x"
        words = self.run_in(sub, "start", "w", "../../harness/args", "one", "two three")
        self.assertEqual(words.stdout, "start=ok\n")
        line = self.run_in(sub, "start", "l", "../../harness/args one 'two three'")
        self.assertEqual(line.stdout, "start=ok\n")
        expected = "state=exited\nexit=5\n<one><two three>\n%s/%s\n" % (self.repo, sub)
        self.assertEqual(self.wait_exited("w", functools.partial(self.run_in, sub)).stdout, expected)
        self.assertEqual(self.wait_exited("l", functools.partial(self.run_in, sub)).stdout, expected)

    def test_one_word_that_names_a_file_with_a_space_runs_that_file(self):
        self.write_script("my tool", "echo ran $#\n")
        self.assertEqual(self.run_it("start", "f", "./my tool").stdout, "start=ok\n")
        self.assertEqual(self.wait_exited("f").stdout, "state=exited\nexit=0\nran 0\n")

    def test_bad_requests_are_refused(self):
        self.assertEqual(self.run_it("start", "a/b", "true").returncode, 2)
        self.assertEqual(self.run_it("start", ".", "true").returncode, 2)
        self.assertEqual(self.run_it("start", "..", "true").returncode, 2)
        self.assertEqual(self.run_it("wait", "none").returncode, 2)
        self.assertEqual(self.run_it("show", "none").returncode, 2)
        self.assertEqual(self.run_it("start", "a").returncode, 2)

    def test_worker_limit_kills_a_child_that_created_a_new_session(self):
        held = tempfile.TemporaryDirectory()
        self.addCleanup(held.cleanup)
        sign = Path(held.name, "printed")
        env = dict(os.environ, NASHI_AGENT_SESSION="1", NASHI_LONG_RUN_LIMIT_S="2",  # limit: the step limit the test provokes
                   **held_at_sign.environment(held.name, "long_run_worker.py", sign))
        child_script = ('import os; print(os.getpid(), os.getsid(0), os.getsid(os.getppid()), flush=True); '
                        'open(%r, "w").write("printed"); os.execlp("sleep", "sleep", "%d")') % (str(sign), HANG_LIMIT)
        started = self.run_it("start", "bounded", "bash", "-c",
                              'setsid python3 -c "$1" & wait', "worker", child_script, env=env)
        self.assertEqual((started.returncode, started.stdout), (0, "start=ok\n"))
        result = self.wait_exited("bounded")
        self.assertTrue(sign.exists(), "no sign: the escaped child printed no pid line before the limit")
        header, pid_line = result.stdout.rsplit("\n", 2)[:2]
        self.assertEqual(result.returncode, 0)
        self.assertEqual(header, "state=exited\nexit=124\nlong-run: stopped at the one-hour limit")
        child, child_session, parent_session = map(int, pid_line.split())
        self.assertEqual(child, child_session)
        self.assertNotEqual(child_session, parent_session)
        self.assertFalse(Path(f"/proc/{child}").exists(), "escaped child survived the limit")

    def test_broker_run_ignores_worker_limit(self):
        env = dict(os.environ, NASHI_LONG_RUN_LIMIT_S="1")  # limit: an input the broker's run ignores
        env.pop("NASHI_AGENT_SESSION", None)
        started = self.run_it("start", "unbounded", "sleep 2; echo finished; exit 6", env=env)
        self.assertEqual((started.returncode, started.stdout), (0, "start=ok\n"))
        result = self.wait_exited("unbounded")
        self.assertEqual((result.returncode, result.stdout), (0, "state=exited\nexit=6\nfinished\n"))

    def test_many_ended_children_are_collected_without_a_scan_for_each(self):
        script = """
import subprocess, sys, time
import long_run_worker as worker
worker.enable_subreaper()
children = [subprocess.Popen(["/bin/true"]) for _ in range(300)]
while any(open(f"/proc/{each.pid}/stat").read().rsplit(")", 1)[1].split()[0] != "Z" for each in children):
    time.sleep(0.01)
scans = []
scan = worker.kill_children
worker.kill_children = lambda preserve: scans.append(len(worker.child_pids())) or scan(preserve)
worker.reap_children(children[0])
print(scans[0], len(worker.child_pids()), children[0].returncode, len(scans) <= 3)
"""
        ran = subprocess.run([sys.executable, "-c", script], capture_output=True, text=True, timeout=HANG_LIMIT,
                             env=dict(os.environ, PYTHONPATH=HARNESS))
        self.assertEqual((ran.stdout.split(), ran.stderr), (["300", "0", "0", "True"], ""))

    def test_worker_preserves_exit_status_and_reaps_leftover_child(self):
        env = dict(os.environ, NASHI_AGENT_SESSION="1", NASHI_LONG_RUN_LIMIT_S=str(HANG_LIMIT))
        started = self.run_it("start", "leftover", "bash", "-c",
                              f'sleep {HANG_LIMIT} & echo "$!"; exit 7', env=env)
        self.assertEqual((started.returncode, started.stdout), (0, "start=ok\n"))
        result = self.wait_exited("leftover")
        self.assertEqual(result.returncode, 0)
        state, status, pid = result.stdout.splitlines()
        self.assertEqual((state, status), ("state=exited", "exit=7"))
        self.assertFalse(Path(f"/proc/{int(pid)}").exists(), "leftover child survived")

    def test_worker_rejects_invalid_limit_values(self):
        for value in ("NaN", "inf", "-1", "0", "3601"):
            with self.subTest(value=value):
                env = dict(os.environ, NASHI_AGENT_SESSION="1", NASHI_LONG_RUN_LIMIT_S=value)
                result = self.run_it("start", "invalid", "true", env=env)
                self.assertEqual(result.returncode, 1)
                self.assertIn("NASHI_LONG_RUN_LIMIT_S must be an integer from 1 to 3600", result.stderr)

    def test_the_runner_names_the_script_and_a_wait_stays_inside_a_tool_call(self):
        # Only the runner runs long commands; every other role is told to keep its calls under four minutes.
        for path in sorted(glob.glob(os.path.join(AGENTS, "nashi-*.md"))):
            with open(path) as f:
                text = f.read()
            if os.path.basename(path) == "nashi-runner.md":
                self.assertIn("harness/long-run start", text)
                self.assertIn("harness/long-run wait", text)
            if os.path.basename(path) != "nashi-console.md":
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
    started = subprocess.run(sys.argv[1:], capture_output=True, text=True, timeout=HANG_LIMIT)
    print(json.dumps([started.returncode, started.stdout, started.stderr]), flush=True)
    sys.stdin.read()
finally:
    owned = Path(f"/proc/self/task/{os.getpid()}/children")
    deadline = time.monotonic() + HANG_LIMIT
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
""".replace("HANG_LIMIT", str(HANG_LIMIT))


class LongRunZombieTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.repo = Path(tmp.name)
        self.run_dir = self.repo / ".harness/long-run/zombie"
        subprocess.run(["git", "init", "-q", self.repo], check=True, timeout=HANG_LIMIT)

    def stop_subreaper(self, process):
        try:
            _, stderr = process.communicate(timeout=HANG_LIMIT)
        except subprocess.TimeoutExpired:
            process.kill()
            process.communicate(timeout=HANG_LIMIT)
            raise
        self.assertEqual(process.returncode, 0, stderr)

    def start(self, *command):
        process = subprocess.Popen(
            [sys.executable, "-c", SUBREAPER, LONG_RUN, "start", "zombie", *command],
            cwd=self.repo, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=subprocess.PIPE, text=True,
        )
        self.addCleanup(self.stop_subreaper, process)
        ready, _, _ = select.select([process.stdout], [], [], HANG_LIMIT)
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
        deadline = time.monotonic() + HANG_LIMIT
        while time.monotonic() < deadline:
            if self.process_state(pid) == "Z":
                return
            time.sleep(0.01)
        self.fail(f"run {pid} did not become a zombie")

    @contextmanager
    def waiter(self):
        with subprocess.Popen(
            [LONG_RUN, "wait", "zombie", "8"], cwd=self.repo,  # limit: the 4 s speed limit is measured against it
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, start_new_session=True,
        ) as process:
            try:
                yield process
            finally:
                try:
                    # Let wait collect its own children even when the timing assertion fails.
                    process.communicate(timeout=HANG_LIMIT)
                except subprocess.TimeoutExpired:
                    os.killpg(process.pid, signal.SIGKILL)
                    process.communicate(timeout=HANG_LIMIT)
                    raise

    def assert_wait_result(self, process, expected):
        try:
            stdout, stderr = process.communicate(timeout=4)  # limit: asserts how soon wait returns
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
                process.communicate(timeout=0.25)  # limit: the running command makes it expire
            self.assertNotEqual(self.process_state(pid), "Z")
            self.release()
            self.assert_wait_result(process, "state=exited\nexit=9\nreleased\n")
        self.await_zombie(pid)

    def test_wait_reports_a_killed_unreaped_run_without_an_exit_file(self):
        pid = self.start("sleep", str(HANG_LIMIT))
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


class AgentLongRunTest(unittest.TestCase):
    def test_names_file_handles_component_and_total_path_limits(self):
        with patch.object(sys, "path", [HARNESS, *sys.path]):
            names_file = runpy.run_path(os.path.join(HARNESS, "agent-run"))["names_file"]
        with tempfile.TemporaryDirectory() as temp:
            cwd = Path(temp)
            existing = cwd / "local script"
            existing.touch()
            path_max = os.pathconf(cwd, "PC_PATH_MAX")
            beyond_path_max = cwd.joinpath(*(["segment"] * (path_max // 8 + 1)))
            self.assertGreater(len(os.fsencode(beyond_path_max)), path_max)
            for path, expected in ((cwd / ("x" * 300), False), (beyond_path_max, False),
                                   (existing, True), (cwd / "missing", False)):
                with self.subTest(expected=expected, path_bytes=len(os.fsencode(path))):
                    self.assertIs(names_file(path), expected)

    def test_a_claude_probe_author_starts_and_awaits_a_run(self):
        scratch = Path(HARNESS).parent / ".harness"
        scratch.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=scratch, prefix="test-long-run-") as temp:
            root = Path(temp)
            repo = root / "repo"
            subprocess.run(["git", "init", "-q", repo], check=True)
            (root / "codex").write_text("#!/bin/sh\necho 'test_long_run: codex was started' >&2\nexit 1\n")
            (root / "claude").write_text("""#!/usr/bin/env python3
import json, os, stat, subprocess, sys
sys.stdin.read()
def long_run(*args):
    done = subprocess.run([os.environ["TEST_LONG_RUN"], *args], cwd=os.environ["TEST_REPO"], capture_output=True, text=True)
    return [done.returncode, done.stdout, done.stderr]
answer = [stat.S_ISSOCK(os.stat(os.environ["NASHI_LONG_RUN_SOCKET"]).st_mode),
          long_run("start", "built", "bash", "-c", "echo ran; exit 7"), long_run("wait", "built", os.environ["TEST_WAIT"])]
print(json.dumps(dict(type="result", subtype="success", is_error=False, session_id="s", num_turns=1, result=json.dumps(answer))))
""")
            for program in ("codex", "claude"):
                (root / program).chmod(0o755)
            agents = root / "agents"
            agents.mkdir()
            (agents / "nashi-probe-author.md").write_text("---\nmodel: test-model\nharness: claude\n---\nTest definition.\n")
            agent_run = root / "agent-run"
            agent_run.write_text(AGENT_RUN_WITH_DEFINITIONS)
            env = dict(os.environ, PATH=str(root) + os.pathsep + os.environ["PATH"], TEST_LONG_RUN=LONG_RUN,
                       TEST_REPO=str(repo), TEST_WAIT=str(HANG_LIMIT), NASHI_RUN_DIR=str(root),
                       NASHI_AGENT_STEP_CAP_S=str(HANG_LIMIT))
            env.pop("NASHI_ITEM", None)
            done = subprocess.run([sys.executable, agent_run, os.path.join(HARNESS, "agent-run"), agents, "probe-author"],
                                  input="test a long command", capture_output=True, env=env, text=True, timeout=HANG_LIMIT)
            self.assertEqual(done.returncode, 0, done.stderr)
            answer = json.loads(done.stdout)
            self.assertEqual(json.loads(answer) if isinstance(answer, str) else answer,
                             [True, [0, "start=ok\n", ""], [0, "state=exited\nexit=7\nran\n", ""]])

    def run_case(self, sandbox, case, *, tool_cleanup=False):
        scratch = Path(HARNESS).parent / ".harness"
        scratch.mkdir(exist_ok=True)
        if case == "subdirectory":
            items = Path(HARNESS).parent / ".worktrees"
            items.mkdir(exist_ok=True)
            item_temp = tempfile.TemporaryDirectory(dir=items, prefix="test-long-run-")
            self.addCleanup(item_temp.cleanup)
        with tempfile.TemporaryDirectory(dir=scratch, prefix="test-long-run-") as temp:
            root = Path(temp)
            fake = root / "codex"
            fake.write_text(FAKE_CODEX)
            fake.chmod(0o755)
            # The real definition may name the other harness; no real session may start from here.
            claude = root / "claude"
            claude.write_text("#!/bin/sh\necho 'test_long_run: claude was started' >&2\nexit 1\n")
            claude.chmod(0o755)
            agents = root / "agents"
            agents.mkdir()
            (agents / "nashi-implementer.md").write_text(
                "---\nmodel: test-implementer-model\nharness: codex\n---\nTest definition.\n")
            agent_run = root / "agent-run"
            agent_run.write_text(AGENT_RUN_WITH_DEFINITIONS)
            if case == "subdirectory":
                repo = Path(item_temp.name)
                subprocess.run(["git", "init", "-q", "--separate-git-dir", root / "git", repo], check=True)
                start_cwd = repo / "source files"
                start_cwd.mkdir()
                (start_cwd / "local-input").touch()
                workspace = repo
            else:
                repo = root / "repo"
                subprocess.run(["git", "init", "-q", repo], check=True)
                start_cwd = repo
                workspace = Path(HARNESS).parent
            if case == "subdirectory":
                stale = repo / "harness"
                stale.mkdir()
                for name in ("long-run", "long_run_client.py", "long_run_worker.py"):
                    script = stale / name
                    script.write_text("#!/bin/sh\nexit 99\n")
                    script.chmod(0o755)
            release = repo / "release"
            os.mkfifo(release)
            env = dict(os.environ, PATH=str(root) + os.pathsep + os.environ["PATH"],
                       NASHI_CODEX_SANDBOX=sandbox, TEST_CASE=case, TEST_LONG_RUN=LONG_RUN,
                       TEST_REPO=str(repo), NASHI_RUN_DIR=str(root), NASHI_LONG_RUN_LIMIT_S=str(4 * HANG_LIMIT),
                       TEST_WORKSPACE=str(workspace), TEST_START_CWD=str(start_cwd),
                       TEST_TOOL_CLEANUP="1" if tool_cleanup else "0",
                       NASHI_AGENT_STEP_CAP_S=str(HANG_LIMIT))
            if case in ("early", "deadline"):
                (root / "sitecustomize.py").write_text(WORKER_ON_REAP)
                env["PYTHONPATH"] = os.pathsep.join(filter(None, (str(root), env.get("PYTHONPATH"))))
            env.pop("NASHI_ITEM", None)
            if case == "subdirectory":
                env["NASHI_ITEM"] = repo.name
            if case == "bounded":
                env["NASHI_AGENT_LEFTOVER_S"] = "1"
            if case == "command-shapes":
                (repo / "command-shapes.json").write_text(json.dumps(command_shapes(repo)))
                env.update(TEST_LONG_RUN_CLIENT=CLIENT, TEST_REQUEST_LIMIT=str(REQUEST_LIMIT))
            # Keep the FIFO open so release can be queued before the worker opens
            # it and a failed worker cannot strand a writer. The deadline case
            # never writes to it, so only agent-run's deadline can end that run.
            gate = os.open(release, os.O_RDWR)
            try:
                done = subprocess.run([sys.executable, agent_run, os.path.join(HARNESS, "agent-run"), agents,
                                       "implementer"],
                                      input="test a long command", capture_output=True,
                                      env=env, text=True, timeout=HANG_LIMIT)
            finally:
                os.close(gate)
            record = json.loads((root / "steps.jsonl").read_text())
            if case == "command-shapes":
                self.assertEqual(done.returncode, 0, done.stderr)
                self.assertEqual(json.loads(done.stdout), "command shapes verified")
                self.assertEqual(record.get("continuations", []), [])
                return
            settled = subprocess.run([LONG_RUN, "wait", "worker", "0"], cwd=repo,  # limit: asks once without waiting
                                     capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(settled.returncode, 0, done.stderr + settled.stderr)
            if case == "deadline":
                self.assertEqual((done.returncode, done.stdout), (1, ""), done.stderr)
                self.assertIn("a descendant process ran past the %d-second step cap" % HANG_LIMIT, done.stderr)
                self.assertTrue((repo / "reaper-saw-live-worker").is_file())
                self.assertTrue(record["terminated_descendants"])
                self.assertTrue(any("long_run_worker.py" in process["command"]
                                    for process in record["ended_processes"]), record)
                self.assertFalse(record.get("terminated_session", False))
                self.assertEqual(settled.stdout, "state=exited\nexit=killed\n")
            else:
                expected = "state=exited\nexit=7\nfinished\n"
                self.assertFalse(record.get("terminated_descendants", False))
                self.assertEqual(done.returncode, 0, done.stderr)
                self.assertEqual(json.loads(done.stdout), expected)
                self.assertEqual(settled.stdout, expected)
                if case == "subdirectory":
                    self.assertTrue((repo / "build-output").is_file())
            continuations = record.get("continuations", [])
            if case != "deadline":
                self.assertNotIn("ended_processes", record)
            if case == "bounded":
                self.assertEqual([r["reason"] for r in continuations], ["running command"])
                self.assertGreater(continuations[0]["seconds_waited"], 3)
            elif case == "early":
                self.assertEqual(len(continuations), 1)
                self.assertEqual(continuations[0]["session"], "test-session")
                self.assertEqual(continuations[0]["reason"], "running command")
                self.assertTrue((repo / "reaper-saw-live-worker").is_file())
                self.assertGreater(continuations[0]["seconds_waited"], 0)
            else:
                self.assertEqual(continuations, [])

    def test_codex_worker_waits_for_its_run_between_commands(self):
        for sandbox in ("on", "off"):
            with self.subTest(sandbox=sandbox):
                self.run_case(sandbox, "wait")

    def test_sandbox_uses_item_workspace_for_a_start_from_a_subdirectory(self):
        self.run_case("on", "subdirectory")

    def test_codex_worker_starts_command_shapes_and_enforces_packet_limit(self):
        for sandbox in ("on", "off"):
            with self.subTest(sandbox=sandbox):
                self.run_case(sandbox, "command-shapes")

    def test_codex_worker_is_continued_after_early_answer(self):
        for sandbox in ("on", "off"):
            with self.subTest(sandbox=sandbox):
                self.run_case(sandbox, "early")

    def test_codex_worker_run_past_the_leftover_bound_is_waited_for(self):
        for sandbox in ("on", "off"):
            with self.subTest(sandbox=sandbox):
                self.run_case(sandbox, "bounded")

    def test_codex_worker_run_is_killed_at_step_deadline(self):
        for sandbox in ("on", "off"):
            with self.subTest(sandbox=sandbox):
                self.run_case(sandbox, "deadline")

    def test_codex_session_runs_survive_tool_cleanup(self):
        for sandbox in ("on", "off"):
            for case in ("wait", "early", "deadline"):
                with self.subTest(sandbox=sandbox, case=case):
                    self.run_case(sandbox, case, tool_cleanup=True)


CHECK_CODEX = """#!/usr/bin/env python3
import fcntl
import json
import os
from pathlib import Path
import re
import shlex
import signal
import subprocess
import sys
import time
import tomllib

args = sys.argv[1:]
case = os.environ["TEST_CHECK_CASE"]
root = Path(os.environ["TEST_CHECK_ROOT"])
git_root = subprocess.check_output(["git", "-C", root, "rev-parse", "--path-format=absolute",
                                    "--git-common-dir"], text=True).strip()
expected_roots = [git_root, os.path.expanduser("~/.cache")]
assert Path(git_root).is_dir()
config = next(arg for arg in args if arg.startswith("permissions.nashi-worker="))
permissions = tomllib.loads(config)["permissions"]["nashi-worker"]
filesystem = permissions["filesystem"]
assert filesystem[":workspace_roots"] == "write"
assert [root for root in expected_roots if filesystem[root] == "write"] == expected_roots
assert filesystem[os.path.expanduser("~/.claude/projects")] == "none"
assert filesystem[os.path.expanduser("~/.codex/sessions")] == "none"
assert permissions["network"]["enabled"] is True
if args[0] == "sandbox":
    assert args[args.index("-P") + 1] == "nashi-worker"
    if case == "fails":
        sys.exit("test sandbox lost the worker")
    assert os.environ["NASHI_AGENT_SESSION"] == "1"
    assert 15 < int(os.environ["NASHI_LONG_RUN_LIMIT_S"]) <= 3600
    command = args[args.index("--") + 1:]
    if case == "wrapper-status":
        assert subprocess.run(command, check=False).returncode == 7
        sys.exit(8)
    os.execvp(command[0], command)

assert args[0] == "exec" and 'default_permissions="nashi-worker"' in args
assert [args[i + 1] for i, arg in enumerate(args) if arg == "--disable"] == ["code_mode", "code_mode_only"]
# Simulate a host configured for human approval in a noninteractive session.
if 'approval_policy="never"' not in args:
    print("Human approval is unavailable in codex exec", file=sys.stderr)
    sys.exit(0)
assert "--dangerously-bypass-approvals-and-sandbox" not in args
assert args[args.index("-m") + 1] == "test-implementer-model"
assert "--output-schema" in args and "--json" in args
# A host with code mode enabled can complete the turn without direct command events.
if case == "code-mode" and not {"features.code_mode=false", "features.code_mode_only=false"} <= set(args):
    print(json.dumps(dict(type="item.completed", item={"type": "agent_message", "text": "Wrapped tool output"})))
    print(json.dumps(dict(type="turn.completed")))
    sys.exit(0)
assert "NASHI_ITEM" not in os.environ
assert os.environ["NASHI_ROLE"] == "implementer"
assert Path(os.environ["NASHI_LONG_RUN_SOCKET"]).is_socket()
assert "shell_environment_policy.set.NASHI_LONG_RUN_SOCKET=" + json.dumps(os.environ["NASHI_LONG_RUN_SOCKET"]) in args
assert 'approval_policy="never"' in args
cwd = Path.cwd()
assert cwd == Path(args[args.index("-C") + 1])
assert cwd.parent == root / ".harness" and (cwd / ".git").is_dir()
hook = root / ".claude/hooks/codex.py"
assert any(str(hook) in arg for arg in args)
with (root / "test-sessions").open("a") as sessions:
    sessions.write("session\\n")
task = sys.stdin.read()
assert "Read forms (" not in task
assert "From inside the item worktree, run long commands" not in task

def event(kind, **fields):
    print(json.dumps(dict(type=kind, **fields)), flush=True)

if case == "undetermined":
    event("turn.failed", error={"message": "usage limit reached"})
    sys.exit(1)
if case == "stopped":
    os.kill(os.getppid(), signal.SIGTERM)
    sys.exit(0)
if case == "launch-error":
    sys.exit("unexpected argument: --invalid")
if case == "unmatched-command":
    event("item.completed", item=dict(id="item_0", type="command_execution",
          command="harness/long-run start codex-session-check true",
          aggregated_output="harness/long-run: No such file or directory", exit_code=127))
    sys.exit(0)
if case == "wrapped-output":
    event("item.completed", item={"type": "agent_message", "text": "Wrapped tool output"})
    event("turn.completed")
    sys.exit(0)
if case == "no-tools":
    event("item.completed", item={"type": "agent_message", "text": "Shell tool was unavailable"})
    event("turn.completed")
    sys.exit(0)
if case in ("deadline", "leftovers"):
    print("stdout before deadline", flush=True)
    print("stderr before deadline", file=sys.stderr, flush=True)
    if case == "leftovers":
        parent = os.getpid()
        if os.fork():
            sys.exit(0)
        os.setsid()
        end = time.monotonic() + HANG_LIMIT
        while os.getppid() == parent and time.monotonic() < end:
            time.sleep(0.01)
        assert os.getppid() != parent, "the session did not exit"
    (root / f"reached-{case}").write_text("reached")
    while True:
        signal.pause()

def tool(index, command):
    words = shlex.split(command)
    assert words[:4] == ["cd", "--", str(cwd), "&&"]
    assert Path(words[4]) == root / "harness/long-run"
    checked = subprocess.run([sys.executable, hook], input=json.dumps(dict(
        cwd=str(cwd), tool_name="exec_command", tool_input={"command": command})),
        text=True, capture_output=True)
    if checked.returncode:
        raise RuntimeError(checked.stderr)
    result = subprocess.run(["bash", "-c", command], text=True, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, timeout=HANG_LIMIT)
    output = result.stdout
    if case == "framed-output":
        output = ("Chunk ID: abc123\\nWall time: 0.2 seconds\\nProcess exited with code 0\\n"
                  "Original token count: 10\\nOutput:\\n" + output)
    event("item.completed", item=dict(id=f"item_{index}", type="command_execution",
          command=shlex.join(["/bin/bash", "-lc", command]), aggregated_output=output,
          exit_code=result.returncode))
    return result

start = re.search(r"First run exactly this command:\\n(.+)", task)[1]
wait = re.search(r"in a later tool call:\\n(.+)", task)[1]
assert "sleep 20 &&" in start  # limit: the text asked for, no wait
if case == "unmatched":
    event("item.completed", item=dict(id="item_0", type="command_execution",
          command="pwd", aggregated_output=str(cwd), exit_code=0))
    event("turn.completed")
    sys.exit(0)
release = cwd / "release"
os.mkfifo(release)
if tool(0, start).returncode == 0:
    run = cwd / ".harness/long-run/codex-session-check"
    if case == "preflight-killed":
        os.kill(int((run / "pid").read_text()), signal.SIGKILL)
    release.write_text("finish\\n")
    with (run / "lock").open() as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
    if case != "no-wait":
        result = tool(1, wait)
        assert result.stdout.startswith("state=exited\\n")
        if case == "missing-file":
            (run / "exit").unlink()
event("item.completed", item={"type": "agent_message", "text": "This prose is not evidence of success or failure."})
event("turn.completed")
""".replace("HANG_LIMIT", str(HANG_LIMIT))


class CheckFlowSteps(Steps):
    def __init__(self, repo, env, *, rebase=False, dirty=False):
        super().__init__(Path(HARNESS, "flows/fix.py"))
        self.repo, self.env, self.rebase = repo, env, rebase
        self.dirty = dirty

    def branch_changes(self, directory, paths):
        if directory != ".worktrees/harness_fixture":
            raise AssertionError(directory)
        driver = runpy.run_path(str(Path(HARNESS, "run-flow")))["Driver"]("fix", "harness/fixture")
        driver.common = driver.load_helper("flow_common")
        return driver.branch_changes(self.repo, paths)

    def answer(self, role, prompt):
        if role == "nashi-implementer":
            self.implementers += 1
            if self.dirty and self.implementers == 2:
                subprocess.run(["git", "commit", "-qm", "commit fixture edit", "--", "harness/long_run_client.py"],
                               cwd=self.repo, env=self.env, check=True, timeout=HANG_LIMIT)
            return {"summary": "implemented"}
        return super().answer(role, prompt)

    def command(self, directory, command):
        if command.startswith(("git ", "harness/agent-run ")):
            if directory != ".worktrees/harness_fixture":
                raise AssertionError(directory)
            done = subprocess.run(shlex.split(command), cwd=self.repo, env=self.env,
                                  capture_output=True, text=True, timeout=HANG_LIMIT)
            output = (done.stdout + done.stderr).rstrip()
            return dict(exit=done.returncode, output=output, json=output, tail=output)
        if self.rebase and command.startswith("harness/preland-lints "):
            self.rebase = False
            subprocess.run(["git", "commit", "--allow-empty", "-qm", "new commit from preland"],
                           cwd=self.repo, env=self.env, check=True, timeout=HANG_LIMIT)
        return super().command(directory, command)


class CodexSessionCheckTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.repo = Path(temp.name)
        self.sessions = self.repo / "test-sessions"
        for path in ("harness/agent-run", "harness/long-run", "harness/long_run_client.py",
                     "harness/long_run_worker.py", "harness/checkout_env.py", "harness/rebase_forms.py", "harness/role_read_forms.py", "harness/flow_common.py", "harness/flows/fix.py",
                     ".claude/hooks/codex.py", ".claude/hooks/pretool.py", "CLAUDE.md"):
            target = self.repo / path
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(Path(HARNESS).parent / path, target)
        definition = self.repo / ".claude/agents/nashi-implementer.md"
        definition.parent.mkdir()
        definition.write_text("---\nmodel: test-implementer-model\nharness: codex\n---\nTest definition.\n")
        bindir = self.repo / "bin"
        bindir.mkdir()
        codex = bindir / "codex"
        codex.write_text(CHECK_CODEX)
        codex.chmod(0o755)
        sleep = bindir / "sleep"
        sleep.write_text('#!/bin/sh\nif [ "$1" = 20 ]; then IFS= read -r release < release; exit; fi\n'
                         'exec /bin/sleep "$@"\n')
        sleep.chmod(0o755)
        self.env = dict(os.environ, PATH=str(bindir) + os.pathsep + os.environ["PATH"],
                        NASHI_CODEX_SANDBOX="on", NASHI_ITEM="harness/fixture",
                        NASHI_AGENT_STEP_CAP_S=str(HANG_LIMIT), TEST_CHECK_ROOT=str(self.repo),
                        GIT_AUTHOR_NAME="Test", GIT_AUTHOR_EMAIL="test@example.invalid",
                        GIT_COMMITTER_NAME="Test", GIT_COMMITTER_EMAIL="test@example.invalid")
        self.env.pop("NASHI_LONG_RUN_LIMIT_S", None)
        self.env.pop("NASHI_AGENT_SESSION", None)
        self.git("init", "-qb", "main")
        self.git("add", "--", "harness", ".claude", "CLAUDE.md")
        self.git("commit", "-qm", "base")
        self.git("switch", "-qc", "item/harness_fixture")

    def git(self, *args):
        subprocess.run(["git", *args], cwd=self.repo, env=self.env, check=True, capture_output=True, timeout=HANG_LIMIT)

    def check(self, case, cap=str(HANG_LIMIT), checkout=None, cap_at=None):
        """With `cap_at` the step cap runs out only once the stand-in has written that file."""
        command = ["harness/agent-run", "--check-long-run"]
        if cap_at:
            command = [sys.executable, "-B", held_at_sign.__file__, str(cap_at), "NASHI_AGENT_STEP_CAP_S",
                       str(self.repo / command[0]), *command[1:]]
        result = subprocess.run(command, cwd=checkout or self.repo,
                                env=dict(self.env, TEST_CHECK_CASE=case, NASHI_AGENT_STEP_CAP_S=cap,
                                         TEST_CHECK_ROOT=str(checkout or self.repo)),
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(result.stderr, "")
        self.assertEqual(len(result.stdout.splitlines()), 1)
        return result.returncode, json.loads(result.stdout)

    def test_judge_requires_tool_output_and_run_files(self):
        for case, code, status, reason in (
                ("works", 0, "works", "agreed with the run's exit status"),
                ("framed-output", 0, "works", "agreed with the run's exit status"),
                ("fails", 1, "fails", "test sandbox lost the worker"),
                ("launch-error", 1, "fails", "unexpected argument: --invalid"),
                ("unmatched-command", 1, "fails", "unmatched command (exit 127): harness/long-run start"),
                ("undetermined", 75, "undetermined", "usage limit reached"),
                ("no-tools", 1, "fails", "Shell tool was unavailable"),
                ("code-mode", 0, "works", "agreed with the run's exit status"),
                ("wrapped-output", 1, "fails", "Wrapped tool output"),
                ("no-wait", 1, "fails", "No successful start and later completed wait"),
                ("unmatched", 1, "fails", "unmatched command (exit 0): pwd"),
                ("missing-file", 1, "fails", "missing or invalid long-run exit file")):
            with self.subTest(case=case):
                actual_code, answer = self.check(case)
                self.assertEqual((actual_code, answer["status"]), (code, status), answer)
                self.assertEqual(set(answer), {"status", "reason"})
                self.assertIn(reason, answer["reason"])
        self.assertEqual(self.sessions.read_text().splitlines(), ["session"] * 12)
        self.assertEqual(list((self.repo / ".harness").iterdir()), [])

    def test_no_codex_session_is_started_for_an_implementer_of_another_harness(self):
        definition = self.repo / ".claude/agents/nashi-implementer.md"
        definition.write_text("---\nmodel: test-implementer-model\n---\nTest definition.\n")
        code, answer = self.check("fails")
        self.assertEqual((code, answer["status"]), (0, "works"), answer)
        self.assertIn("no Codex session was started", answer["reason"])
        self.assertFalse(self.sessions.exists())

    def test_sandbox_preflight_requires_the_detached_run_to_survive(self):
        for case, code, detail in (
                ("works", 0, ""),
                ("wrapper-status", 1, "broker worker wrapper exit 8"),
                ("preflight-killed", 1, "state=exited\nexit=killed"),
                ("undetermined", 0, "warning: Codex long-run check undetermined")):
            with self.subTest(case=case):
                env = dict(self.env, TEST_CHECK_CASE=case, NASHI_LONG_RUN_LIMIT_S="invalid")
                done = subprocess.run(["harness/agent-run", "--preflight"], cwd=self.repo,
                                      env=env,
                                      capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(done.returncode, code, done.stdout + done.stderr)
                if case == "works":
                    self.assertEqual((done.stdout, done.stderr), ("", ""))
                elif case == "wrapper-status":
                    self.assertIn("expected one long-run worker wrapper to exit with status 7", done.stdout)
                    self.assertIn(detail, done.stdout)
                    self.assertEqual(done.stderr, "")
                elif case == "preflight-killed":
                    self.assertIn("Codex long-run check failed", done.stdout)
                    self.assertIn(detail, done.stdout)
                    self.assertIn("worker wrapper signal 9", done.stdout)
                    self.assertIn("transport directory: <transport> uid=", done.stdout)
                    self.assertIn("mode=0700", done.stdout)
                    self.assertIn("allow those namespaces", done.stdout)
                    self.assertIn("set `NASHI_CODEX_SANDBOX=off` in ~/.nashi.env", done.stdout)
                else:
                    self.assertIn(detail, done.stderr)
                    self.assertIn("usage limit reached", done.stderr)
        self.assertEqual(self.sessions.read_text().splitlines(), ["session"] * 4)

    def assert_check_blocked(self, case, diagnostic):
        done = subprocess.run(["harness/agent-run", "--preflight"], cwd=self.repo,
                              env=dict(self.env, TEST_CHECK_CASE=case),
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        self.assertEqual(done.stdout, "")
        self.assertIn("warning: Codex long-run check undetermined", done.stderr)
        self.assertIn(diagnostic, done.stderr)
        code, answer = self.check(case)
        self.assertEqual((code, answer["status"]), (75, "undetermined"), answer)
        self.assertIn(diagnostic, answer["reason"])

    def assert_check_fails(self, diagnostic):
        done = subprocess.run(["harness/agent-run", "--preflight"], cwd=self.repo,
                              env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 1, done.stdout + done.stderr)
        self.assertIn("Codex long-run check failed", done.stdout)
        self.assertIn(diagnostic, done.stdout)
        self.assertEqual(done.stderr, "")
        code, answer = self.check("works")
        self.assertEqual((code, answer["status"]), (1, "fails"), answer)
        self.assertIn(diagnostic, answer["reason"])

    def test_git_failure_fails_the_judge_and_preflight(self):
        git = self.repo / "bin" / "git"
        git.write_text("#!/bin/sh\nexit 42\n")
        git.chmod(0o755)
        self.assert_check_fails("returned non-zero exit status 42.")

    def test_scratch_setup_failure_fails_the_judge_and_preflight(self):
        (self.repo / ".harness").touch()
        self.assert_check_fails("[Errno 17] File exists")

    def test_invalid_git_writable_root_fails_the_judge_and_preflight(self):
        git = self.repo / "bin" / "git"
        real_git = shlex.quote(shutil.which("git"))
        git.write_text('#!/bin/sh\nif [ "$3" = rev-parse ]; then echo missing-root; exit 0; fi\n'
                       f'exec {real_git} "$@"\n')
        git.chmod(0o755)
        self.assert_check_fails("Codex Git writable root is not a directory: missing-root")

    def test_signal_blocks_the_judge_and_warns_in_preflight(self):
        self.assert_check_blocked("stopped", "the Codex session was stopped by a signal")
        self.assertEqual(list((self.repo / ".harness").iterdir()), [])

    def test_check_from_linked_checkout_uses_common_git_directory(self):
        linked = self.repo / ".worktrees/harness_fixture"
        linked.parent.mkdir()
        self.git("worktree", "add", "--detach", str(linked))
        self.assertTrue((linked / ".git").is_file())
        code, answer = self.check("works", checkout=linked)
        self.assertEqual((code, answer["status"]), (0, "works"), answer)

    def test_judge_reports_deadline_failures_with_captured_output(self):
        for case, reason in (("deadline", "Codex exceeded the session deadline"),
                             ("leftovers", "Codex left descendants running past the session deadline")):
            with self.subTest(case=case):
                sign = self.repo / f"reached-{case}"
                code, answer = self.check(case, cap="2", cap_at=sign)  # limit: the step cap the test provokes
                self.assertTrue(sign.exists(), f"no sign: the Codex stand-in wrote no {sign.name}")
                self.assertEqual((code, answer["status"]), (1, "fails"), answer)
                self.assertIn(reason, answer["reason"])
                self.assertIn("stdout before deadline", answer["reason"])
                self.assertIn("stderr before deadline", answer["reason"])
        self.assertEqual(list((self.repo / ".harness").iterdir()), [])

    def install_resume_client(self):
        codex = self.repo / "bin/codex"
        codex.write_text(codex.read_text().replace(
            "args = sys.argv[1:]",
            """args = sys.argv[1:]
if args[-2:] == ["features", "list"]:
    assert {"code_mode", "code_mode_only"} <= set(args)
    print("code_mode under development false")
    print("code_mode_only under development false")
    print("code_mode_host stable " + ("false" if "code_mode_host" in args else "true"))
    sys.exit(0)""",
        ).replace(
            '== ["code_mode", "code_mode_only"]',
            '== ["code_mode", "code_mode_only"] + (["code_mode_host"] if '
            'os.environ.get("NASHI_CODEX_HOST_CONTROL") == "1" else [])',
        ).replace(
            'assert "--output-schema" in args and "--json" in args',
            """if Path.cwd().name.startswith("codex-resume-check-"):
    assert "--json" in args
    schema = json.loads(Path(args[args.index("--output-schema") + 1]).read_text())
    assert set(schema["required"]) == {"summary", "probeFindings", "areas", "open", "unmet"}
    cwd = Path.cwd()
    assert cwd == Path(args[args.index("-C") + 1])
    assert cwd.parent == root / ".harness" and cwd.name.startswith("codex-resume-check-")
    assert (cwd / ".git").is_dir() and "NASHI_ITEM" not in os.environ
    assert os.environ["NASHI_ROLE"] == "implementer"
    assert any(str(root / ".claude/hooks/codex.py") in arg for arg in args)
    # The fake service stores its transcript outside the check's scratch directory.
    transcript = root / "fake-codex-transcript"
    task = sys.stdin.read()
    resume = "resume" in args
    sample_dir = cwd / ("host-disabled" if resume else "baseline")

    def sample_tools(nested):
        for label in (("direct", "nested") if nested else ("direct",)):
            target = sample_dir / "workdir"
            command = "pwd -P > " + shlex.quote(str(sample_dir / f"cwd-{label}"))
            assert command in task and str(target) in task
            inp = dict(command=command)
            if label == "direct":
                inp["workdir"] = str(target)
            event = dict(cwd=str(cwd), tool_name="exec_command", tool_input=inp)
            if label == "nested" and case != "flat-tools":
                event["tool_namespace"] = "functions"
            subprocess.run([sys.executable, root / ".claude/hooks/codex.py"], input=json.dumps(event),
                           text=True, check=True, timeout=HANG_LIMIT)
            subprocess.run(["bash", "-c", command], cwd=target, check=True, timeout=HANG_LIMIT)

    print(json.dumps(dict(type="thread.started", thread_id="fake-thread")))
    with (root / "resume-processes").open("a") as calls:
        calls.write(("resume" if resume else "fresh") + chr(10))
    if resume:
        assert args[-3:] == ["--", "fake-thread", "-"]
        assert (cwd / "session").read_text().strip() == "fake-thread"
        token = transcript.read_text()
        assert task.startswith("This is the next message") and token not in task
        if case == "resume-limit":
            print(json.dumps(dict(type="turn.failed", error="usage limit reached")))
            sys.exit(1)
        if case == "resume-refused":
            sys.exit("session not found")
        sample_tools(nested=case == "persistent-tools")
        answer = token if case in ("works", "flat-tools", "persistent-tools") else "wrong-token"
    elif "Remember this token for the next message:" in task:
        transcript.write_text(re.search(r"next message: ([a-f0-9]{48})", task)[1])
        assert not (cwd / "session").exists()
        sample_tools(nested=True)
        answer = "READY"
    else:
        assert case == "resume-refused"
        answer = transcript.read_text()
    Path(args[args.index("-o") + 1]).write_text(json.dumps(
        dict(summary=answer, probeFindings=[], areas=[], open=[], unmet="")))
    sys.exit(0)
assert "--json" in args""".replace("HANG_LIMIT", str(HANG_LIMIT))))

    def test_resume_check_judges_two_steps_and_requires_continuation_and_recall(self):
        self.install_resume_client()
        calls = self.repo / "resume-processes"
        for case, code, status, reason, launches in (
            ("works", 0, "works", "returned the token", ["fresh", "resume"]),
            ("flat-tools", 0, "works", "comparison inconclusive", ["fresh", "resume"]),
            ("persistent-tools", 0, "works", "persisted with code_mode_host also disabled", ["fresh", "resume"]),
            ("wrong-token", 1, "fails", "did not return the token", ["fresh", "resume"]),
            ("resume-refused", 1, "fails", "refused the stored session id", ["fresh", "resume", "fresh"]),
            ("resume-limit", 75, "undetermined", "usage limit reached", ["fresh", "resume"]),
        ):
            with self.subTest(case=case):
                calls.unlink(missing_ok=True)
                done = subprocess.run(["harness/agent-run", "--check-resume"], cwd=self.repo,
                                      env=dict(self.env, TEST_CHECK_CASE=case),
                                      capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(done.stderr, "")
                self.assertEqual(len(done.stdout.splitlines()), 1)
                answer = json.loads(done.stdout)
                self.assertEqual((done.returncode, answer["status"]), (code, status), answer)
                self.assertEqual(set(answer), {"status", "reason"})
                self.assertIn(reason, answer["reason"])
                if case == "works":
                    report = answer["reason"].split("Workdir samples: ", 1)[1].split(". The distinct nested route", 1)[0]
                    samples = json.loads(report)
                    self.assertIn("evidence that the host setting enabled the route", answer["reason"])
                    settings = json.loads(answer["reason"].split("Effective CLI features: ", 1)[1])
                    self.assertEqual(settings, {
                        "baseline": dict(code_mode=False, code_mode_only=False, code_mode_host=True),
                        "host_disabled": dict(code_mode=False, code_mode_only=False, code_mode_host=False),
                    })
                    self.assertEqual(samples["baseline"], {
                        "direct": dict(fields=["cwd", "tool_input", "tool_name"],
                                       input_fields=["command", "workdir"], directory_fields=["tool_input.workdir"],
                                       tool_name="exec_command", namespace=None,
                                       ran_in="<scratch>/baseline/workdir"),
                        "nested": dict(fields=["cwd", "tool_input", "tool_name", "tool_namespace"],
                                       input_fields=["command"], directory_fields=[],
                                       tool_name="exec_command", namespace="functions", ran_in="<scratch>/baseline/workdir"),
                    })
                    self.assertEqual(samples["host_disabled"], {
                        "direct": dict(samples["baseline"]["direct"], ran_in="<scratch>/host-disabled/workdir"),
                    })
                self.assertEqual(calls.read_text().splitlines(), launches)
                self.assertEqual(list((self.repo / ".harness").iterdir()), [])

    def test_resume_check_is_undetermined_without_codex(self):
        path = self.repo / "git-only"
        path.mkdir()
        (path / "git").symlink_to(shutil.which("git"))
        done = subprocess.run([sys.executable, "harness/agent-run", "--check-resume"], cwd=self.repo,
                              env=dict(self.env, PATH=str(path)), capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((done.returncode, done.stderr), (75, ""))
        self.assertEqual(len(done.stdout.splitlines()), 1)
        self.assertEqual(json.loads(done.stdout), dict(status="undetermined", reason="codex is not installed"))

    def test_resume_flow_rechecks_after_preland_rebase(self):
        self.install_resume_client()
        run = self.flow_case("works", path="harness/agent-run", rebase=True)
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        events = [event.get("command", event["type"]) for event in run["events"]]
        first, second = [i for i, event in enumerate(events) if event == "harness/agent-run --check-resume"]
        self.assertLess(first, events.index("nashi-reviewer"))
        self.assertLess(events.index("harness/preland-lints harness/fixture"), second)
        self.assertLess(second, events.index("harness/land harness/fixture"))

    def test_resume_flow_blocks_or_repairs_a_check_that_does_not_work(self):
        self.install_resume_client()
        for case, status, attempts, reason, path in (
            ("resume-limit", "blocked", 1, "usage limit reached", ".claude/hooks/codex.py"),
            ("wrong-token", "stuck", 3, "did not return the token", "harness/agent-run"),
        ):
            with self.subTest(case=case):
                run = self.flow_case(case, path=path)
                self.assertEqual(run["result"]["status"], status, run["result"])
                self.assertIn(reason, run["result"]["reason"])
                self.assert_no_review_or_land(run)
                events = [event.get("command", event["type"]) for event in run["events"]]
                self.assertEqual(events.count("harness/agent-run --check-resume"), attempts)
                if status == "stuck":
                    prompts = [event["prompt"] for event in run["events"] if event["type"] == "nashi-implementer"]
                    self.assertEqual(len(prompts), 3)
                    self.assertIn(reason, prompts[1])
                    self.assertIn("This failure repeated.", prompts[2])

    def flow_case(self, case, *, watched=True, rebase=False, dirty=False, path=None):
        path = path or ("harness/long_run_client.py" if watched else "unrelated.txt")
        with (self.repo / path).open("a") as stream:
            stream.write("# fixture branch change\n")
        self.git("add", "--", path)
        self.git("commit", "-qm", "branch edit")
        if dirty:
            with (self.repo / path).open("a") as stream:
                stream.write("# uncommitted fixture change\n")
        steps = CheckFlowSteps(self.repo, dict(self.env, TEST_CHECK_CASE=case), rebase=rebase, dirty=dirty)
        return steps.run(dict(id="harness/fixture", kind="fix", goal="test", milestone=4, started=True))

    def test_flow_judges_the_branch_before_review_and_rechecks_after_preland_rebase(self):
        run = self.flow_case("works", rebase=True)
        events = [event.get("command", event["type"]) for event in run["events"]]
        self.assertEqual(run["result"]["status"], "landed")
        check = "harness/agent-run --check-long-run"
        first, second = [index for index, event in enumerate(events) if event == check]
        self.assertLess(first, events.index("nashi-reviewer"))
        self.assertLess(events.index("harness/preland-lints harness/fixture"), second)
        self.assertLess(second, events.index("harness/land harness/fixture"))
        self.assertEqual(self.sessions.read_text().splitlines(), ["session", "session"])

    def test_flow_retries_the_same_failure_twice_then_sticks(self):
        run = self.flow_case("fails")
        self.assertEqual(run["result"]["status"], "stuck")
        self.assertIn("three times in a row", run["result"]["reason"])
        prompts = [event["prompt"] for event in run["events"] if event["type"] == "nashi-implementer"]
        self.assertEqual(len(prompts), 3)
        self.assertIn("test sandbox lost the worker", prompts[1])
        self.assertIn("This failure repeated.", prompts[2])
        self.assert_no_review_or_land(run)
        self.assertEqual(self.sessions.read_text().splitlines(), ["session"] * 3)

    def test_flow_requests_repair_before_checking_dirty_long_run_paths(self):
        run = self.flow_case("works", dirty=True)
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        prompts = [event["prompt"] for event in run["events"] if event["type"] == "nashi-implementer"]
        self.assertEqual(len(prompts), 2)
        self.assertIn("Commit or remove uncommitted changes to the Codex long-run paths", prompts[1])
        self.assertIn("M harness/long_run_client.py", prompts[1])
        events = [event.get("command", event["type"]) for event in run["events"]]
        self.assertLess(
            max(i for i, event in enumerate(events) if event == "nashi-implementer"),
            events.index("harness/agent-run --check-long-run"),
        )
        self.assertEqual(self.sessions.read_text().splitlines(), ["session"])

    def test_flow_bounds_varying_check_failures_and_dirty_path_repairs_together(self):
        attempts = iter(range(1, 9))
        attempt = 0
        dirty = " M harness/long_run_client.py"
        original = CheckFlowSteps.command

        def command(steps, directory, name):
            nonlocal attempt
            if name.startswith("git status --porcelain "):
                attempt = next(attempts)
                return dict(exit=0, output=dirty if attempt % 2 == 0 else "")
            if name == "harness/agent-run --check-long-run":
                reason = "wait (exit 0): state=running\n" * attempt + "exit=killed"
                output = json.dumps(dict(status="fails", reason=reason))
                return dict(exit=1, output=output, json=output, tail=output)
            return original(steps, directory, name)

        with patch.object(CheckFlowSteps, "command", command):
            run = self.flow_case("fails")
        self.assertEqual(run["result"]["status"], "stuck")
        self.assertEqual(run["result"]["reason"],
                         "Codex long-run check reached the limit of 8 failures.\n"
                         "Commit or remove uncommitted changes to the Codex long-run paths before judging them.\n"
                         + dirty)
        events = run["events"]
        self.assertEqual(sum(event["type"] == "nashi-implementer" for event in events), 8)
        self.assertEqual(sum(event.get("command") == "harness/agent-run --check-long-run" for event in events), 4)
        self.assert_no_review_or_land(run)

    def test_flow_blocks_on_undetermined(self):
        run = self.flow_case("undetermined")
        self.assertEqual(run["result"]["status"], "blocked")
        self.assertIn("usage limit reached", run["result"]["reason"])
        self.assert_no_review_or_land(run)
        self.assertEqual(self.sessions.read_text().splitlines(), ["session"])

    def test_flow_does_not_start_a_session_for_unrelated_changes(self):
        run = self.flow_case("fails", watched=False)
        self.assertEqual(run["result"]["status"], "landed")
        self.assertFalse(self.sessions.exists())
        commands = [event.get("command") for event in run["events"]]
        self.assertNotIn("harness/agent-run --check-long-run", commands)
        self.assertNotIn("harness/agent-run --check-resume", commands)
        self.assertFalse((self.repo / "resume-processes").exists())

    def assert_no_review_or_land(self, run):
        self.assertNotIn("nashi-reviewer", [event["type"] for event in run["events"]])
        self.assertNotIn("harness/land harness/fixture", [event.get("command") for event in run["events"]])


if __name__ == "__main__":
    unittest.main()
