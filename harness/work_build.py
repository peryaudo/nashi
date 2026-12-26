#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The kept build of kind work, made after a landing (harness/first-build.md, "The work build").

WorkBuild is the dispatcher's side: it starts, stops and records the run of this script, one at a
time, at the lowest priority. The script brings the checkout of its own to main's committed tip
and runs `tools/build --make-work-build` there; its last line of standard output is one JSON line.
"""
import fcntl
import json
import os
import shutil
import signal
import subprocess
import sys
import time

from long_run_worker import enable_subreaper
from run_reaper import collect_ended
import work_cpu

CHECKOUT = os.path.join(".worktrees", "_work-build")
NICE = 19
# The build has half the CPUs, so that alone it does not fill the machine.
SHARE = 2
# How often the run records its processor time.
SAMPLE_S = 2
A_DAY = 86400
STOP_SECONDS = 15
SOURCE = os.path.abspath(__file__)


class WorkBuild:
    """The dispatcher's hold on the build. `memory` is the dispatcher's, saved by it; `report` takes
    (event name, fields) and `tell` the text of a request to the planner."""

    def __init__(self, root, state, memory, report, tell):
        self.root, self.memory, self.report, self.tell = root, memory, report, tell
        self.output = os.path.join(state, "work-build.out")
        self.child, self.tip = None, None

    def running(self):
        return self.child is not None and self.child.poll() is None

    def due(self, tip, now):
        """Whether the newest tip has none yet, or the day's making of every unit has come."""
        last = self.memory.get("work_build")
        return last is None or last["tip"] != tip or not 0 <= now - last["at"] < A_DAY

    def tick(self, tip, wanted, now=None):
        """Records a build that ended; stops one that is not wanted; starts one that is due."""
        now = time.time() if now is None else now
        if self.child is not None and self.child.poll() is not None:
            self.ended(now)
        if not wanted:
            self.stop()
        elif self.child is None and os.path.isfile(os.path.join(self.root, "toolchain", "build")) and self.due(tip, now):
            self.start(tip)

    def start(self, tip):
        command = ["nice", "-n", str(NICE)]
        if shutil.which("ionice"):
            command += ["ionice", "-c", "3"]
        read_fd, write_fd = os.pipe()
        with os.fdopen(read_fd) as reply, open(self.output, "w") as out:
            try:
                child = subprocess.Popen(
                    [*command, sys.executable, "-B", os.path.join(self.root, "harness", "run_reaper.py"), str(write_fd),
                     sys.executable, "-B", os.path.join(self.root, "harness", "work_build.py")],
                    cwd=self.root, stdin=subprocess.DEVNULL, stdout=out, stderr=subprocess.STDOUT,
                    start_new_session=True, pass_fds=(write_fd,))
            finally:
                os.close(write_fd)
            if not reply.readline():
                child.wait()
                raise ValueError("the reaper of the work build failed to start")
        self.child, self.tip = child, tip
        self.report("work-build-started", tip=tip)

    def stop(self):
        """Ends the build and all it started. It is due again."""
        if self.child is None:
            return
        if self.child.poll() is not None:
            self.ended(time.time())
            return
        self.child.send_signal(signal.SIGTERM)
        try:
            self.child.wait(STOP_SECONDS)
        except subprocess.TimeoutExpired:
            raise ValueError("the work build did not end")
        self.child = None
        self.report("work-build-stopped", tip=self.tip)

    def ended(self, now):
        status, self.child = self.child.returncode, None
        answer = None
        try:
            with open(self.output, errors="replace") as f:
                lines = f.read().splitlines()
            answer = json.loads(lines[-1])
        except (OSError, ValueError, IndexError):
            lines = []
        if not isinstance(answer, dict) or type(answer.get("kept")) is not bool:
            answer = {"kept": False, "reason": "exit %s: %s" % (status, "\n".join(lines)[-500:])}
        if answer.get("busy"):
            return  # another dispatcher's build holds the lock: due again
        # A failed build is not tried again before main moves or a day has passed.
        self.memory["work_build"] = {"tip": answer.get("commit") or self.tip, "at": now}
        self.report("work-build-ended", **answer)
        # A build that can never be kept would cost after every landing and save nothing.
        if answer["kept"]:
            self.memory.pop("work_build_failure", None)
        elif self.memory.get("work_build_failure") != answer.get("reason"):
            self.memory["work_build_failure"] = answer.get("reason")
            self.tell("The work build of main %s was not kept (harness/first-build.md, \"The work build\"): %s"
                      % (self.memory["work_build"]["tip"], str(answer.get("reason"))[-1000:]))
        if differences := answer.get("interface_differences"):
            self.tell("The kept work build found units whose interface differs when made again from the same "
                      "inputs, a defect of the reuse of units (harness/target-reuse.md): %s, at main %s."
                      % (", ".join(map(str, differences)), self.memory["work_build"]["tip"]))


def git(where, *args):
    done = subprocess.run(["git", "-C", where, *args], stdin=subprocess.DEVNULL, capture_output=True, text=True,
                          errors="replace")
    if done.returncode:
        raise ValueError("git %s ended with status %d: %s" % (args[0], done.returncode, done.stderr.strip()[-500:]))
    return done.stdout.strip()


def checkout(root, commit):
    """The checkout of the build at `commit`. Its units stay where git can bring it there."""
    tree = os.path.join(root, CHECKOUT)
    if os.path.lexists(tree) and (os.path.islink(tree) or not os.path.isdir(tree)):
        raise ValueError("%s is not a directory; move it away" % tree)
    if os.path.isfile(os.path.join(tree, ".git")):
        try:
            # Only the holder of the lock runs git here, so a lock of the index is a stopped run's.
            index_lock = git(tree, "rev-parse", "--path-format=absolute", "--git-path", "index.lock")
            if os.path.lexists(index_lock):
                os.remove(index_lock)
            git(tree, "checkout", "--quiet", "--detach", commit)
            return tree
        except ValueError as error:
            print("work_build: the checkout is made anew: %s" % error, file=sys.stderr)
    if os.path.isdir(tree):
        shutil.rmtree(tree)
    git(root, "worktree", "prune")
    os.makedirs(os.path.dirname(tree), exist_ok=True)
    git(root, "worktree", "add", "--quiet", "--detach", tree, commit)
    return tree


def build(tree, cpus, sample):
    """Runs tools/build in the checkout, calling `sample` while it works and once when it ended."""
    command = ["bash", "-c", '. harness/env.sh && exec tools/build --make-work-build --cpus "$1"', "work_build", str(cpus)]
    with subprocess.Popen(command, cwd=tree, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, text=True,
                          errors="replace") as child:
        while True:
            try:
                output = child.communicate(timeout=SAMPLE_S)[0]
                break
            except subprocess.TimeoutExpired:
                collect_ended(child)
                sample()
    sample()
    return subprocess.CompletedProcess(command, child.returncode, output)


def recorder(root):
    """Records the run's processor time. Where that fails, tools/load counts all of it as busy."""
    try:
        record = work_cpu.Recorder(os.path.join(root, work_cpu.RECORD))
    except (OSError, ValueError, IndexError) as error:
        print("work_build: the run's processor time is not recorded: %s" % error, file=sys.stderr)
        return lambda: None

    def sample():
        try:
            record.sample()
        except OSError as error:
            print("work_build: the run's processor time is not recorded: %s" % error, file=sys.stderr)

    return sample


def make(root):
    """One build of main's tip. Returns the answer and the exit status."""
    state = os.path.join(root, "harness", "state")
    os.makedirs(state, exist_ok=True)
    with open(os.path.join(state, "work-build.lock"), "a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return {"kept": False, "busy": True, "reason": "another work build runs"}, 0
        sample = recorder(root)
        try:
            commit = git(root, "rev-parse", "--verify", "refs/heads/main^{commit}")
            tree = checkout(root, commit)
            cpus = max(1, len(os.sched_getaffinity(0)) // SHARE)
            done = build(tree, cpus, sample)
        except (OSError, ValueError) as error:
            return {"kept": False, "reason": str(error)}, 3
        try:
            answer = json.loads(done.stdout.splitlines()[-1])
            if not isinstance(answer, dict) or type(answer.get("kept")) is not bool:
                raise ValueError("no answer")
        except (ValueError, IndexError):
            answer = {"kept": False, "reason": "tools/build ended with status %d and no answer" % done.returncode}
        return dict(answer, commit=commit), done.returncode


def main():
    if sys.argv[1:]:
        print("usage: harness/work_build.py", file=sys.stderr)
        return 2
    # What the run starts stays below it, so that its processor time is counted as the run's.
    enable_subreaper()
    answer, status = make(os.path.dirname(os.path.dirname(SOURCE)))
    print(json.dumps(answer, sort_keys=True), flush=True)
    return status


if __name__ == "__main__":
    sys.exit(main())
