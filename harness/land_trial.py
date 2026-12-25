#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Ends a landing's `make check` when the rebase that follows it must stop (land-result.md,
"A conflict found while the check runs").

`watched` is harness/land's side: it runs the check, looks at main and ends the check's processes.
As a script, `land_trial.py <worktree> <tip> <main> <parent pid>` is one trial: it replays the
commits of <tip> onto <main> in a repository of its own, which borrows the objects of the item's,
and prints {"stops": [paths]}, the paths of the first stop that needs a worker.
"""
import ctypes
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time

sys.dont_write_bytecode = True
from long_run_worker import enable_subreaper, reap_children
from record_files import is_record
from run_reaper import shared_oracle

LOOK_S = 20
TRIAL_S = 30
POLL_S = 0.1
END_S = 2
PREFIX = "nashi-trial-"


def judged(path):
    """Whether a rebase stop in the file needs no worker: the flow takes the target's."""
    return path.startswith("conformance/goldens/") or path in {
        "conformance/PASSING.txt", "conformance/VARYING.txt", "conformance/STATUS.json",
    }


def parents():
    """{pid: parent pid} of the processes there are."""
    found = {}
    for entry in os.scandir("/proc"):
        if not entry.name.isdigit():
            continue
        try:
            text = Path(entry.path, "stat").read_bytes()
        except (FileNotFoundError, ProcessLookupError):
            continue
        # The command's name, in parentheses, may hold spaces and parentheses.
        found[int(entry.name)] = int(text.rpartition(b")")[2].split()[1])
    return found


def descendants():
    """The processes this one started, at any depth, without the shared oracle and what it started."""
    children = {}
    for pid, parent in parents().items():
        children.setdefault(parent, []).append(pid)
    found, open_pids = [], [os.getpid()]
    while open_pids:
        for pid in children.get(open_pids.pop(), []):
            if not shared_oracle(pid):
                found.append(pid)
                open_pids.append(pid)
    return found


def collect_ended(tracked):
    """Collects adopted processes that have ended; the status of a tracked one stays for its Popen."""
    while True:
        try:
            ended = os.waitid(os.P_ALL, 0, os.WEXITED | os.WNOHANG | os.WNOWAIT)
        except ChildProcessError:
            return
        if ended is None or ended.si_pid in tracked:
            return
        os.waitpid(ended.si_pid, 0)


def end_processes(child):
    """Ends the check: SIGTERM first, so that git takes its lock files with it, then SIGKILL."""
    for pid in descendants():
        try:
            os.kill(pid, signal.SIGTERM)
        except ProcessLookupError:
            pass
    deadline = time.monotonic() + END_S
    while time.monotonic() < deadline:
        child.poll()
        collect_ended({child.pid} if child.returncode is None else set())
        if not descendants():
            break
        time.sleep(POLL_S)
    reap_children(child, preserve=shared_oracle)


def watched(argv, root, wt, seen, **options):
    """Runs the check `argv` with Popen's `options`, trying the rebase whenever main is no longer `seen`.

    Returns (status, stop, failed): the check's status, or None with stop = {"main", "paths"} when
    the check was ended for a conflict; failed says why a trial could not be made, or is None."""
    enable_subreaper()
    tip = subprocess.run(["git", "-C", wt, "rev-parse", "HEAD"], capture_output=True, text=True, check=True)
    tip = tip.stdout.strip()
    child = subprocess.Popen(argv, **options)
    trial = onto = failed = None
    look = time.monotonic() + LOOK_S
    began = 0.0
    try:
        while True:
            try:
                return child.wait(timeout=POLL_S), None, failed
            except subprocess.TimeoutExpired:
                pass
            if trial is not None and trial.poll() is not None:
                said, errors = trial.communicate()
                status, trial = trial.returncode, None
                try:
                    stops = json.loads(said)["stops"] if status == 0 else None
                except (ValueError, KeyError, TypeError):
                    stops = None
                if stops is None:
                    failed = f"the trial exited {status}: " + errors.decode("utf-8", "replace").strip()
                elif stops:
                    end_processes(child)
                    return None, dict(main=onto, paths=stops), failed
            elif trial is not None and time.monotonic() - began > TRIAL_S + END_S:
                trial.terminate()
                trial.communicate()
                trial, failed = None, f"the trial did not end in {TRIAL_S} seconds"
            if trial is None and time.monotonic() >= look:
                began = time.monotonic()
                look = began + LOOK_S
                read = subprocess.run(["git", "-C", root, "rev-parse", "--verify", "refs/heads/main"],
                                      capture_output=True, text=True, errors="replace")
                if read.returncode:
                    failed = f"could not read main: {read.stderr.strip()}"
                elif read.stdout.strip() != seen:
                    seen = onto = read.stdout.strip()
                    # A session of its own: what kills the landing's group leaves it to clean up.
                    trial = subprocess.Popen(
                        [sys.executable, "-B", os.path.abspath(__file__), wt, tip, onto, str(os.getpid())],
                        stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                        start_new_session=True)
            collect_ended({process.pid for process in (child, trial) if process and process.returncode is None})
    finally:
        if trial is not None:
            trial.terminate()
            trial.communicate()


class Repository:
    """git commands of one trial, each ended with everything it started when the trial's time is up."""

    def __init__(self, deadline, env):
        self.deadline, self.env, self.cwd = deadline, env, None

    def git(self, *args, statuses=(0,), data=None, env=None):
        process = subprocess.Popen(["git", *args], cwd=self.cwd, env=dict(self.env, **(env or {})),
                                   stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                   start_new_session=True)
        try:
            said, errors = process.communicate(data, timeout=max(0, self.deadline - time.monotonic()))
        except BaseException:
            # The merge drivers are in git's group.
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            process.communicate()
            raise
        if process.returncode not in statuses:
            raise RuntimeError(f"git {' '.join(args)} exited {process.returncode}: "
                               + errors.decode("utf-8", "replace").strip()[-1000:])
        return process.returncode, said


def set_up(repo, wt, temporary, tip, onto):
    """A bare repository in `temporary` that merges as the worktree's does and takes the new objects."""
    repo.cwd = wt
    common = os.fsdecode(repo.git("rev-parse", "--path-format=absolute", "--git-common-dir")[1]).rstrip("\n")
    status, settings = repo.git("config", "-z", "--get-regexp", r"^(merge|diff)\.|^core\.attributesfile$",
                                statuses=(0, 1))
    repo.cwd = temporary
    bare = os.path.join(temporary, "repository")
    repo.git("init", "-q", "--bare", bare)
    with open(os.path.join(bare, "objects", "info", "alternates"), "wb") as stream:
        stream.write(os.fsencode(os.path.join(common, "objects")) + b"\n")
    repo.env["GIT_DIR"] = bare
    for entry in settings.split(b"\0")[:-1] if status == 0 else []:
        key, newline, value = entry.partition(b"\n")
        repo.git("config", "--add", os.fsdecode(key), os.fsdecode(value) if newline else "true")
    attributes = os.path.join(common, "info", "attributes")
    if os.path.lexists(attributes):
        if not os.path.isfile(attributes):
            raise RuntimeError("info/attributes is not a file")
        os.makedirs(os.path.join(bare, "info"), exist_ok=True)
        shutil.copyfile(attributes, os.path.join(bare, "info", "attributes"))
    # What a merge driver reads of a rebase under way (tools/api-docs-merge).
    os.mkdir(os.path.join(bare, "rebase-merge"))
    for name, commit in (("orig-head", tip), ("onto", onto)):
        Path(bare, "rebase-merge", name).write_text(commit + "\n", encoding="ascii")


def taking(repo, temporary, tree, source, paths):
    """`tree` with the entries `source` has at the paths."""
    def entries(revision):
        said = repo.git("--literal-pathspecs", "ls-tree", "-r", "-z", "--full-tree", revision, "--", *paths)[1]
        return {entry.partition(b"\t")[2]: entry for entry in said.split(b"\0")[:-1]}

    old, new = entries(tree), entries(source)
    if old == new:
        return tree
    index = dict(GIT_INDEX_FILE=os.path.join(temporary, "index"))
    repo.git("read-tree", tree, env=index)
    gone = b"".join(b"0 " + b"0" * len(source) + b"\t" + path + b"\0" for path in old)
    repo.git("update-index", "-z", "--index-info", data=gone + b"".join(e + b"\0" for e in new.values()), env=index)
    return repo.git("write-tree", env=index)[1].decode().strip()


def replay(repo, temporary, tip, onto):
    """The paths of the first stop of rebasing `tip` onto `onto` that needs a worker, or []."""
    listed = repo.git("rev-list", "--reverse", "--topo-order", "--no-merges", "--cherry-pick", "--right-only",
                      f"{onto}...{tip}")[1].decode().split()
    result = onto
    for commit in listed:
        # The attributes are those of the tree the commit is replayed on, as in a checkout.
        said = repo.git(f"--attr-source={result}", "merge-tree", "--write-tree", "--name-only", "--no-messages",
                        "-z", f"--merge-base={commit}^", result, commit, statuses=(0, 1))[1]
        tree, *conflicted = [os.fsdecode(field) for field in said.split(b"\0") if field]
        # The rebase keeps the target's BACKLOG.md.
        conflicted = sorted(set(conflicted) - {"BACKLOG.md"})
        stops = [path for path in conflicted if not is_record(path) and not judged(path)]
        if stops:
            return stops
        tree = taking(repo, temporary, tree, result, ["BACKLOG.md", *conflicted])
        result = repo.git("commit-tree", tree, "-p", result, "-m", "replayed")[1].decode().strip()
    return []


def trial(wt, tip, onto):
    env = {key: value for key, value in os.environ.items()
           if key not in ("GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE", "GIT_COMMON_DIR", "GIT_OBJECT_DIRECTORY")}
    env.update(LC_ALL="C", NASHI_REBASE_DRIVER_REPAIR="1", GIT_AUTHOR_NAME="trial", GIT_COMMITTER_NAME="trial",
               GIT_AUTHOR_EMAIL="trial@invalid", GIT_COMMITTER_EMAIL="trial@invalid")
    repo = Repository(time.monotonic() + TRIAL_S, env)
    repo.cwd = wt
    gitdir = Path(os.fsdecode(repo.git("rev-parse", "--absolute-git-dir")[1]).rstrip("\n"))
    # One landing of an item runs at a time, so another directory is of a trial that was killed.
    for left in gitdir.glob(PREFIX + "*"):
        shutil.rmtree(left)
    temporary = tempfile.mkdtemp(prefix=PREFIX, dir=gitdir)
    try:
        set_up(repo, wt, temporary, tip, onto)
        return replay(repo, temporary, tip, onto)
    finally:
        signal.signal(signal.SIGTERM, signal.SIG_IGN)
        shutil.rmtree(temporary)


def main(wt, tip, onto, parent):
    signal.signal(signal.SIGTERM, lambda *_: sys.exit("ended"))
    # The end of the landing ends the trial, which then removes its directory.
    pr_set_pdeathsig = 1
    if ctypes.CDLL(None, use_errno=True).prctl(pr_set_pdeathsig, signal.SIGTERM, 0, 0, 0) == -1:
        raise OSError(ctypes.get_errno(), os.strerror(ctypes.get_errno()))
    if os.getppid() != int(parent):
        sys.exit("the landing has ended")
    try:
        stops = trial(wt, tip, onto)
    except subprocess.TimeoutExpired:
        sys.exit(f"git did not end in the trial's {TRIAL_S} seconds")
    except (OSError, RuntimeError) as error:
        sys.exit(str(error))
    print(json.dumps(dict(stops=stops)))


if __name__ == "__main__":
    main(*sys.argv[1:])
