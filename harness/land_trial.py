#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Stops a landing's `make check` when the rebase after it cannot apply (land-result.md,
"A conflict found while the check runs").

harness/land calls `watched`, and harness/landing_clashes calls `tried`.
`land_trial.py <worktree> <tip> <main> <pid of the landing> [<earlier tip>]` is one trial, whose JSON
answer is {"stops": [paths]}. With an earlier tip, `tip` is replayed onto what that one makes of main
(landing-clashes.md).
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
    """Whether the flow resolves a rebase stop in the file by itself, with the target's copy."""
    return path.split("/")[:2] == ["conformance", "goldens"] or path in {
        "conformance/PASSING.txt", "conformance/VARYING.txt", "conformance/STATUS.json",
    }


def parent_pids():
    """{pid: parent pid} of each process."""
    found = {}
    for entry in os.scandir("/proc"):
        if not entry.name.isdigit():
            continue
        try:
            text = Path(entry.path, "stat").read_bytes()
        except (FileNotFoundError, ProcessLookupError):
            continue
        found[int(entry.name)] = int(text.rpartition(b")")[2].split()[1])
    return found


def started_pids():
    """Every process below this one, but the shared oracle and those below it."""
    children = {}
    for pid, parent in parent_pids().items():
        children.setdefault(parent, []).append(pid)
    found, pending_pids = [], [os.getpid()]
    while pending_pids:
        for pid in children.get(pending_pids.pop(), []):
            if not shared_oracle(pid):
                found.append(pid)
                pending_pids.append(pid)
    return found


def wait_for_orphans(tracked):
    """Waits for ended orphans, and leaves the status of those in `tracked` to their Popen."""
    while True:
        try:
            ended = os.waitid(os.P_ALL, 0, os.WEXITED | os.WNOHANG | os.WNOWAIT)
        except ChildProcessError:
            return
        if ended is None or ended.si_pid in tracked:
            return
        os.waitpid(ended.si_pid, 0)


def stop_check(child):
    """SIGTERM, on which git removes its lock files, and SIGKILL after END_S seconds."""
    for pid in started_pids():
        try:
            os.kill(pid, signal.SIGTERM)
        except ProcessLookupError:
            pass
    deadline = time.monotonic() + END_S
    while time.monotonic() < deadline:
        child.poll()
        wait_for_orphans({child.pid} if child.returncode is None else set())
        if not started_pids():
            break
        time.sleep(POLL_S)
    reap_children(child, preserve=shared_oracle)


def start(wt, tip, onto, *earlier):
    """One trial as a process of its own, which ends when this one does."""
    return subprocess.Popen(
        [sys.executable, "-B", os.path.abspath(__file__), wt, tip, onto, str(os.getpid()), *earlier],
        stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, start_new_session=True)


def answer_of(trial):
    """(the stops of an ended trial, None), or (None, why it gave no answer)."""
    output, errors = trial.communicate()
    try:
        stops = json.loads(output)["stops"] if trial.returncode == 0 else None
    except (ValueError, KeyError, TypeError):
        stops = None
    if stops is None:
        return None, f"the trial exited {trial.returncode}: " + errors.decode("utf-8", "replace").strip()
    return stops, None


def abandon(trial):
    trial.terminate()
    trial.communicate()


def tried(wt, tip, onto, earlier):
    """(the paths where `tip` stops on `onto` with `earlier` on it, None), or (None, why not known)."""
    try:
        trial = start(wt, tip, onto, earlier)
    except OSError as error:
        return None, f"the trial could not start: {error}"
    try:
        trial.wait(timeout=TRIAL_S + END_S)
        return answer_of(trial)
    except subprocess.TimeoutExpired:
        return None, f"the trial did not end in {TRIAL_S} seconds"
    finally:
        if trial.returncode is None:
            abandon(trial)


def watched(argv, root, wt, seen, **options):
    """Runs the check `argv` with Popen's `options` and starts a trial for each new main after `seen`.

    Returns (status, stop, failed): the check's status, or None with stop = {"main", "paths"} when
    the check was stopped for a conflict; failed is the diagnostic of a trial that gave no answer."""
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
                stops, unanswered = answer_of(trial)
                trial = None
                if unanswered:
                    failed = unanswered
                elif stops:
                    stop_check(child)
                    return None, dict(main=onto, paths=stops), failed
            elif trial is not None and time.monotonic() - began > TRIAL_S + END_S:
                abandon(trial)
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
                    trial = start(wt, tip, onto)
            wait_for_orphans({process.pid for process in (child, trial) if process and process.returncode is None})
    finally:
        if trial is not None:
            abandon(trial)


class Repository:
    """The git commands of one trial, under one deadline."""

    def __init__(self, deadline, env):
        self.deadline, self.env, self.cwd = deadline, env, None

    def git(self, *args, exit_codes=(0,), data=None, env=None):
        process = subprocess.Popen(["git", *args], cwd=self.cwd, env=dict(self.env, **(env or {})),
                                   stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                   start_new_session=True)
        try:
            output, errors = process.communicate(data, timeout=max(0, self.deadline - time.monotonic()))
        except BaseException:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            process.communicate()
            raise
        if process.returncode not in exit_codes:
            raise RuntimeError(f"git {' '.join(args)} exited {process.returncode}: "
                               + errors.decode("utf-8", "replace").strip()[-1000:])
        return process.returncode, output


def set_up(repo, wt, temporary):
    """A bare repository in `temporary`, with the worktree's merge merge_config and objects."""
    repo.cwd = wt
    common = os.fsdecode(repo.git("rev-parse", "--path-format=absolute", "--git-common-dir")[1]).rstrip("\n")
    listing = repo.git("config", "-z", "--list")[1]
    repo.cwd = temporary
    bare = os.path.join(temporary, "repository")
    repo.git("init", "-q", "--bare", bare)
    with open(os.path.join(bare, "objects", "info", "alternates"), "wb") as stream:
        stream.write(os.fsencode(os.path.join(common, "objects")) + b"\n")
    repo.env["GIT_DIR"] = bare
    for entry in listing.split(b"\0")[:-1]:
        key, newline, value = entry.partition(b"\n")
        if key.split(b".")[0] not in (b"merge", b"diff") and key != b"core.attributesfile":
            continue
        repo.git("config", "--add", os.fsdecode(key), os.fsdecode(value) if newline else "true")
    attributes = os.path.join(common, "info", "attributes")
    if os.path.lexists(attributes):
        if not os.path.isfile(attributes):
            raise RuntimeError("info/attributes is not a file")
        os.makedirs(os.path.join(bare, "info"), exist_ok=True)
        shutil.copyfile(attributes, os.path.join(bare, "info", "attributes"))
    os.mkdir(os.path.join(bare, "rebase-merge"))


def with_entries_of(repo, temporary, tree, other, paths):
    """`tree` with the entries of `other` at the paths."""
    def entries(revision):
        listing = repo.git("ls-tree", "-r", "-z", "--full-tree", revision)[1]
        rows = ((entry.partition(b"\t")[2], entry) for entry in listing.split(b"\0")[:-1])
        return {path: entry for path, entry in rows if os.fsdecode(path) in paths}

    old, new = entries(tree), entries(other)
    if old == new:
        return tree
    index = dict(GIT_INDEX_FILE=os.path.join(temporary, "index"))
    repo.git("read-tree", tree, env=index)
    gone = b"".join(b"0 " + b"0" * len(other) + b"\t" + path + b"\0" for path in old)
    repo.git("update-index", "-z", "--index-info", data=gone + b"".join(new[path] + b"\0" for path in new), env=index)
    return repo.git("write-tree", env=index)[1].decode().strip()


def replay(repo, temporary, tip, onto):
    """(the paths of the first stop in rebasing `tip` onto `onto` that a worker must resolve, or [];
    the commit the replay came to)."""
    for name, commit in (("orig-head", tip), ("onto", onto)):
        Path(temporary, "repository", "rebase-merge", name).write_text(commit + "\n", encoding="ascii")
    listed = repo.git("rev-list", "--reverse", "--topo-order", "--no-merges", "--cherry-pick", "--right-only",
                      f"{onto}...{tip}")[1].decode().split()
    result = onto
    for commit in listed:
        merged = repo.git(f"--attr-source={result}", "merge-tree", "--write-tree", "--name-only", "--no-messages",
                        "-z", f"--merge-base={commit}^", result, commit, exit_codes=(0, 1))[1]
        tree, *conflicted = [os.fsdecode(field) for field in merged.split(b"\0") if field]
        conflicted = sorted(set(conflicted) - {"BACKLOG.md"})
        stops = [path for path in conflicted if not is_record(path) and not judged(path)]
        if stops:
            return stops, result
        tree = with_entries_of(repo, temporary, tree, result, ["BACKLOG.md", *conflicted])
        result = repo.git("commit-tree", tree, "-p", result, "-m", "replayed")[1].decode().strip()
    return [], result


def trial(wt, tip, onto, earlier=None):
    env = {key: value for key, value in os.environ.items()
           if key not in ("GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE", "GIT_COMMON_DIR", "GIT_OBJECT_DIRECTORY")}
    env.update(LC_ALL="C", NASHI_REBASE_DRIVER_REPAIR="1", GIT_AUTHOR_NAME="trial", GIT_COMMITTER_NAME="trial",
               GIT_AUTHOR_EMAIL="trial@invalid", GIT_COMMITTER_EMAIL="trial@invalid")
    repo = Repository(time.monotonic() + TRIAL_S, env)
    repo.cwd = wt
    gitdir = Path(os.fsdecode(repo.git("rev-parse", "--absolute-git-dir")[1]).rstrip("\n"))
    for left in gitdir.glob(PREFIX + "*"):
        shutil.rmtree(left)
    temporary = tempfile.mkdtemp(prefix=PREFIX, dir=gitdir)
    try:
        set_up(repo, wt, temporary)
        if earlier:
            stops, onto = replay(repo, temporary, earlier, onto)
            if stops:
                raise RuntimeError("the earlier tip does not replay onto main")
        return replay(repo, temporary, tip, onto)[0]
    finally:
        signal.signal(signal.SIGTERM, signal.SIG_IGN)
        shutil.rmtree(temporary)


def main(wt, tip, onto, parent, earlier=None):
    signal.signal(signal.SIGTERM, lambda *_: sys.exit("ended"))
    pr_set_pdeathsig = 1
    if ctypes.CDLL(None, use_errno=True).prctl(pr_set_pdeathsig, signal.SIGTERM, 0, 0, 0) == -1:
        raise OSError(ctypes.get_errno(), os.strerror(ctypes.get_errno()))
    if os.getppid() != int(parent):
        sys.exit("the landing has ended")
    try:
        stops = trial(wt, tip, onto, earlier)
    except subprocess.TimeoutExpired:
        sys.exit(f"git did not end in the trial's {TRIAL_S} seconds")
    except (OSError, RuntimeError) as error:
        sys.exit(str(error))
    print(json.dumps(dict(stops=stops)))


if __name__ == "__main__":
    main(*sys.argv[1:])
