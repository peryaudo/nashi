#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The commands of the root checkout that meet another git process's index.lock.

Writers of main wait for each other by .git/nashi-main.lock, but any git command may take the index's
own lock for a moment. `run` repeats a write of the index that git refused for that lock, and `read`
runs a `git diff` of the work tree on a copy of the index, which `git diff` refreshes even under
GIT_OPTIONAL_LOCKS=0. No command here removes a lock.

    harness/root_index.py write <root> <count> <path>... <git argument>...
    harness/root_index.py read <root> <git argument>...

`write` repeats only while HEAD and the content of the <count> paths stay what the first try started
from. NASHI_INDEX_LOCK_WAIT_S shortens the wait of LIMIT_S seconds, for tests.
"""
import hashlib
import math
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import time

LIMIT_S = 60.0
LIMIT_ENV = "NASHI_INDEX_LOCK_WAIT_S"
POLL_S = 0.2
EXISTS = re.compile(rb"^(?:fatal|error): Unable to create '(.*)': File exists\.$", re.M)
# The name of a holdout probe may stand in another process's command (PROMPT.md §7.4).
HIDDEN = re.compile(r"(conformance/(?:holdout|goldens/_holdout)|oracle/queue)\S*")


def limit_s():
    text = os.environ.get(LIMIT_ENV)
    if text is None:
        return LIMIT_S
    try:
        value = float(text)
    except ValueError:
        value = math.nan
    if not 0 <= value <= LIMIT_S:
        sys.exit(f"root_index: {LIMIT_ENV} is not a number of seconds from 0 to {LIMIT_S:g}")
    return value


def asked(root, *args):
    done = subprocess.run(["git", "-C", root, *args], capture_output=True,
                          env=dict(os.environ, GIT_OPTIONAL_LOCKS="0"))
    if done.returncode:
        sys.exit(f"root_index: git {args[0]} failed (exit {done.returncode}): "
                 + os.fsdecode(done.stderr).strip())
    return done.stdout


def digest(path):
    try:
        mode = os.lstat(path).st_mode
    except (FileNotFoundError, NotADirectoryError):
        return "absent"
    if stat.S_ISLNK(mode):
        return "link " + os.readlink(path)
    if not stat.S_ISREG(mode):
        return f"type {stat.S_IFMT(mode)}"
    with open(path, "rb") as stream:
        return f"file {mode & stat.S_IXUSR} {hashlib.file_digest(stream, 'sha256').hexdigest()}"


def state(root, paths):
    """HEAD, its branch, and the content of the files that `paths` name."""
    names = set(paths)
    if paths:
        listed = asked(root, "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--with-tree=HEAD",
                       "--", *paths)
        names.update(os.fsdecode(name) for name in listed.split(b"\0") if name)
    return (asked(root, "rev-parse", "HEAD"), asked(root, "rev-parse", "--symbolic-full-name", "HEAD"),
            {name: digest(os.path.join(root, name)) for name in names})


def is_git_in(root, proc, words):
    """Whether the process is a git command that works in the root checkout, not in a worktree."""
    name = os.path.basename(words[0])
    if name != "git" and not name.startswith("git-"):
        return False
    where = os.readlink(os.path.join(proc, "cwd"))
    for option, value in zip(words[1:], words[2:]):
        if option == "-C":
            where = os.path.join(where, value)
    where = os.path.realpath(where)
    inside = lambda top: where == top or where.startswith(top + os.sep)
    return inside(root) and not inside(os.path.join(root, ".worktrees"))


def holders(root, lock):
    """A line for each process that has the lock open or runs git in the root, as far as /proc tells."""
    root, lock = os.path.realpath(root), os.path.realpath(lock)
    found = []
    try:
        entries = sorted(int(name) for name in os.listdir("/proc") if name.isdigit())
    except OSError:
        return found
    for pid in entries:
        if pid == os.getpid():
            continue
        proc = f"/proc/{pid}"
        try:
            with open(os.path.join(proc, "cmdline"), "rb") as stream:
                words = [os.fsdecode(word) for word in stream.read().split(b"\0")[:-1]]
        except OSError:
            continue
        how = []
        try:
            fds = os.listdir(os.path.join(proc, "fd"))
        except OSError:
            fds = []
        for fd in fds:
            try:
                if os.readlink(os.path.join(proc, "fd", fd)) == lock:
                    how.append("has it open")
                    break
            except OSError:
                continue
        try:
            if words and is_git_in(root, proc, words):
                how.append("runs git in the root")
        except OSError:
            pass
        if how:
            command = HIDDEN.sub(r"\1/...", " ".join(" ".join(words).split()))[:300]
            found.append(f"process {pid} ({', '.join(how)}): {command}")
    return found


def report(root, lock, waited):
    try:
        age = f"its age is {time.time() - os.lstat(lock).st_mtime:.0f} s"
    except FileNotFoundError:
        age = "it is gone now"
    found = holders(root, lock) or ["no process that has it open or runs git in the root was found"]
    lines = [f"git's index lock {lock} was there after {waited:.0f} s of tries; {age}", *found]
    return "".join(f"root_index: {line}\n" for line in lines).encode("utf-8", errors="replace")


def run(root, args, paths=(), **options):
    """`git -C root args`, tried again while the root's index.lock is in the way, for up to the limit.
    Returns the last try, with stdout as `options` say and its standard error as bytes."""
    limit = limit_s()
    lock = os.path.join(os.fsdecode(asked(root, "rev-parse", "--absolute-git-dir")).rstrip("\n"), "index.lock")
    first = state(root, paths)
    began = time.monotonic()

    def attempt():
        # Untranslated messages; the descriptors, the main lock's among them, pass to git as ever.
        done = subprocess.run(["git", "-C", root, *args], stderr=subprocess.PIPE, close_fds=False,
                              env=dict(os.environ, LC_ALL="C.UTF-8", LANGUAGE=""), **options)
        said = EXISTS.search(done.stderr) if done.returncode else None
        locked = bool(said) and os.path.realpath(os.fsdecode(said[1])) == os.path.realpath(lock)
        return done, locked

    done, locked = attempt()
    if locked:
        print(f"root_index: waiting for {lock}", file=sys.stderr, flush=True)
    while locked:
        while os.path.lexists(lock) and time.monotonic() - began < limit:
            time.sleep(POLL_S)
        if os.path.lexists(lock):
            break
        if state(root, paths) != first:
            done.stderr += (b"root_index: not tried again: HEAD or the content of the paths changed "
                            b"while the index was locked\n")
            return done
        done, locked = attempt()
        if time.monotonic() - began >= limit:
            break
    if locked:
        done.stderr += report(root, lock, time.monotonic() - began)
    return done


def read(root, args):
    """The exit status of `git -C root args`, which may refresh the index, run on a copy of it."""
    index = os.fsdecode(asked(root, "rev-parse", "--git-path", "index")).rstrip("\n")
    with tempfile.TemporaryDirectory(prefix="root-index-") as scratch:
        copy = os.path.join(scratch, "index")
        # With its time, by which git tells a file it must read again.
        shutil.copy2(os.path.join(root, index), copy)
        return subprocess.run(["git", "-C", root, *args], env=dict(os.environ, GIT_INDEX_FILE=copy)).returncode


def main(argv):
    if len(argv) >= 3 and argv[0] == "read":
        return read(argv[1], argv[2:])
    if len(argv) >= 4 and argv[0] == "write" and argv[2].isdigit() and len(argv) > 3 + int(argv[2]):
        count = int(argv[2])
        done = run(argv[1], argv[3 + count:], argv[3:3 + count])
        sys.stderr.buffer.write(done.stderr)
        return done.returncode if done.returncode >= 0 else 128 - done.returncode
    print("usage: harness/root_index.py write <root> <count> <path>... <git argument>... | "
          "read <root> <git argument>...", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
