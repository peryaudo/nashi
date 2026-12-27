#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Stops a landing's `make check` when the rebase after it cannot apply (land-result.md,
"A conflict found while the check runs").

harness/land calls `watched`, and harness/landing_clashes calls `tried`.
`land_trial.py <worktree> <tip> <main> <pid of the landing> [<earlier tip>]` is one trial, whose JSON
answer is {"stops": [paths]}. With an earlier tip, `tip` is replayed onto what that one makes of main
(landing-clashes.md).
"""
from contextlib import nullcontext
import ctypes
import json
import os
from pathlib import Path
import resource
import shutil
import signal
import subprocess
import sys
import tempfile
import time
from time import process_time

sys.dont_write_bytecode = True
from long_run_worker import enable_subreaper, reap_children
from record_files import is_record, keeps_after_conflict
from run_reaper import shared_oracle

LOOK_S = 20
TRIAL_S = 595
TRIAL_CPU_S = 30
RETRY_S = 60
MAX_RETRY_S = 600
CPU_POLL_S = 0.25
POLL_S = 0.1
END_S = 2
PREFIX = "nashi-trial-"


def judged(path):
    """Whether the flow resolves a rebase stop in the file by itself, with the target's copy."""
    return path.split("/")[:2] == ["conformance", "goldens"] or path in {
        "conformance/PASSING.txt", "conformance/VARYING.txt", "conformance/STATUS.json",
    }


def process_stats():
    """Linux process IDs, parents and CPU ticks, including each process's waited-for children."""
    found = {}
    for entry in os.scandir("/proc"):
        if not entry.name.isdigit():
            continue
        try:
            fields = Path(entry.path, "stat").read_bytes().rpartition(b")")[2].split()
        except (FileNotFoundError, ProcessLookupError):
            continue
        found[int(entry.name)] = (int(fields[1]), sum(int(field) for field in fields[11:15]))
    return found


def descendants(root, stats, preserve=lambda _: False):
    children = {}
    for pid, (parent, _) in stats.items():
        children.setdefault(parent, []).append(pid)
    found, pending_pids = [], [root]
    while pending_pids:
        for pid in children.get(pending_pids.pop(), []):
            if not preserve(pid):
                found.append(pid)
                pending_pids.append(pid)
    return found


def started_pids():
    return descendants(os.getpid(), process_stats(), preserve=shared_oracle)


def cpu_seconds(root):
    stats = process_stats()
    return sum(stats[pid][1] for pid in [root, *descendants(root, stats)] if pid in stats) / os.sysconf("SC_CLK_TCK")


class BudgetExceeded(RuntimeError):
    """A command hit either its processor budget or its elapsed-time backstop."""


class Budget:
    def __init__(self, elapsed, cpu, root=None):
        self.elapsed, self.cpu, self.root = elapsed, cpu, root
        self.deadline = time.monotonic() + elapsed

    def check_cpu(self, used):
        if used >= self.cpu:
            raise BudgetExceeded(f"exceeded {self.cpu} seconds of processor time")

    def communicate(self, process):
        if self.root is not None:
            children = resource.getrusage(resource.RUSAGE_CHILDREN)
            self.check_cpu(process_time() + children.ru_utime + children.ru_stime)
        while True:
            remaining = self.deadline - time.monotonic()
            if remaining <= 0:
                raise BudgetExceeded(f"exceeded {self.elapsed} seconds of elapsed time")
            try:
                return process.communicate(timeout=min(remaining, CPU_POLL_S))
            except subprocess.TimeoutExpired:
                self.check_cpu(cpu_seconds(self.root if self.root is not None else process.pid))


def kill_group(process):
    for pid in descendants(process.pid, process_stats(), preserve=shared_oracle):
        try:
            os.kill(pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
    try:
        os.killpg(process.pid, signal.SIGKILL)
    except ProcessLookupError:
        pass
    process.wait(timeout=END_S)


def bounded_command(argv, *, budget, data=None, **options):
    # Supply all input before the first timed poll. The child owns its descriptor after spawn.
    with (nullcontext(subprocess.DEVNULL) if data is None else tempfile.TemporaryFile()) as stdin:
        if data is not None:
            stdin.write(data)
            stdin.seek(0)
        process = subprocess.Popen(argv, stdin=stdin, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                   start_new_session=True, **options)
    try:
        output, errors = budget.communicate(process)
    except BaseException:
        try:
            kill_group(process)
        finally:
            # Close our end even if a descendant has escaped the command's process group.
            process.stdout.close()
            process.stderr.close()
        raise
    return subprocess.CompletedProcess(argv, process.returncode, output, errors)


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
    with tempfile.TemporaryFile() as output, tempfile.TemporaryFile() as errors:
        # A trial can return more paths than fit in a pipe while the landing polls.
        trial = subprocess.Popen(
            [sys.executable, "-B", os.path.abspath(__file__), wt, tip, onto, str(os.getpid()), *earlier],
            stdin=subprocess.DEVNULL, stdout=output, stderr=errors, start_new_session=True)
        trial.output, trial.errors = os.dup(output.fileno()), os.dup(errors.fileno())
    return trial


def answer_of(trial):
    """(the stops of an ended trial, None), or (None, why it gave no answer)."""
    with os.fdopen(trial.output, "rb") as output, os.fdopen(trial.errors, "rb") as errors:
        output.seek(0)
        errors.seek(0)
        try:
            stops = json.load(output)["stops"] if trial.returncode == 0 else None
        except (ValueError, KeyError, TypeError):
            stops = None
        if (not isinstance(stops, list) or not all(isinstance(path, str) and path for path in stops)
                or len(stops) != len(set(stops))):
            diagnostic = errors.read().decode("utf-8", "replace").strip()
            return None, f"the trial exited {trial.returncode}: {diagnostic or 'no usable answer'}"
        return stops, None


def abandon(trial):
    try:
        trial.terminate()
        try:
            trial.wait(timeout=END_S)
        except subprocess.TimeoutExpired:
            kill_group(trial)
    finally:
        os.close(trial.output)
        os.close(trial.errors)


def one_try(wt, tip, onto, *earlier):
    try:
        trial = start(wt, tip, onto, *earlier)
    except OSError as error:
        return None, f"the trial could not start: {error}"
    try:
        trial.wait(timeout=TRIAL_S + END_S)
    except subprocess.TimeoutExpired:
        abandon(trial)
        return None, f"the trial exceeded {TRIAL_S} seconds of elapsed time"
    return answer_of(trial)


def tried(wt, tip, onto, earlier, counts):
    """Try once more before giving up on a rebase onto an earlier landing."""
    for repeat in (False, True):
        counts["made"] += 1
        counts["repeated"] += repeat
        stops, failed = one_try(wt, tip, onto, earlier)
        if failed is None:
            return stops, None
    counts["given_up"] += 1
    return None, failed


def watched(argv, root, wt, seen, counts=None, fault=None, **options):
    """Watch a check for item faults and rebase stops, retrying unanswered trials with backoff."""
    if counts is None:
        counts = dict(made=0, repeated=0, given_up=0)
    enable_subreaper()
    tip = subprocess.run(["git", "-C", wt, "rev-parse", "HEAD"], capture_output=True, text=True, check=True)
    tip = tip.stdout.strip()
    child = subprocess.Popen(argv, **options)
    trial = onto = failed = pending = None
    look = time.monotonic() + LOOK_S
    retry_at, delay, deadline = 0.0, RETRY_S, 0.0

    def unanswered(reason):
        nonlocal failed, pending, retry_at, delay
        failed, pending = reason, onto
        retry_at = time.monotonic() + delay
        delay = min(delay * 2, MAX_RETRY_S)

    try:
        while True:
            try:
                return child.wait(timeout=POLL_S), None, failed
            except subprocess.TimeoutExpired:
                pass
            if fault is not None and fault.is_file():
                stop_check(child)
                return None, {"fault": True}, failed
            now = time.monotonic()
            if trial is not None and trial.poll() is not None:
                stops, reason = answer_of(trial)
                trial = None
                if reason:
                    unanswered(reason)
                elif stops:
                    stop_check(child)
                    return None, dict(main=onto, paths=stops), failed
            elif trial is not None and now >= deadline:
                abandon(trial)
                trial = None
                unanswered(f"the trial exceeded {TRIAL_S} seconds of elapsed time")
            if trial is None and (now >= look or (pending is not None and now >= retry_at)):
                look = now + LOOK_S
                read = subprocess.run(["git", "-C", root, "rev-parse", "--verify", "refs/heads/main"],
                                      capture_output=True, text=True, errors="replace")
                if read.returncode:
                    failed = f"could not read main: {read.stderr.strip()}"
                    if pending is not None and now >= retry_at:
                        retry_at = now + LOOK_S
                else:
                    current = read.stdout.strip()
                    repeat = current == pending
                    if pending is not None and not repeat:
                        counts["given_up"] += 1
                        pending = None
                    if current != seen or (repeat and now >= retry_at):
                        if not repeat:
                            delay = RETRY_S
                        seen = onto = current
                        pending = None
                        counts["made"] += 1
                        counts["repeated"] += repeat
                        deadline = time.monotonic() + TRIAL_S + END_S
                        try:
                            trial = start(wt, tip, onto)
                        except OSError as error:
                            unanswered(f"the trial could not start: {error}")
            wait_for_orphans({process.pid for process in (child, trial) if process and process.returncode is None})
    finally:
        if trial is not None:
            abandon(trial)
        if trial is not None or pending is not None:
            counts["given_up"] += 1


class Repository:
    """The git commands of one trial, under one deadline."""

    def __init__(self, budget, env):
        self.budget, self.env, self.cwd = budget, env, None

    def git(self, *args, exit_codes=(0,), data=None, env=None):
        done = bounded_command(["git", *args], budget=self.budget, data=data, cwd=self.cwd,
                               env=dict(self.env, **(env or {})))
        if done.returncode not in exit_codes:
            raise RuntimeError(f"git {' '.join(args)} exited {done.returncode}: "
                               + done.stderr.decode("utf-8", "replace").strip()[-1000:])
        return done.returncode, done.stdout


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


def replay(repo, temporary, tip, onto, can_keep):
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
        stops = [path for path in conflicted if not can_keep(path) and not judged(path)]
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
    repo = Repository(Budget(TRIAL_S, TRIAL_CPU_S, root=os.getpid()), env)
    repo.cwd = wt
    gitdir = Path(os.fsdecode(repo.git("rev-parse", "--absolute-git-dir")[1]).rstrip("\n"))
    for left in gitdir.glob(PREFIX + "*"):
        shutil.rmtree(left)
    temporary = tempfile.mkdtemp(prefix=PREFIX, dir=gitdir)
    try:
        set_up(repo, wt, temporary)
        if earlier:
            stops, onto = replay(repo, temporary, earlier, onto, is_record)
            if stops:
                raise RuntimeError("the earlier tip does not replay onto main")
        # Before admission, wait for conflicts that would need a resolution
        # and another judge run. Once a check is running, let it finish.
        return replay(repo, temporary, tip, onto, is_record if earlier else keeps_after_conflict)[0]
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
    except BudgetExceeded as error:
        sys.exit(f"git in the trial {error}")
    except (OSError, RuntimeError) as error:
        sys.exit(str(error))
    print(json.dumps(dict(stops=stops)))


if __name__ == "__main__":
    main(*sys.argv[1:])
