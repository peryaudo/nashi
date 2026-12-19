# SPDX-License-Identifier: Apache-2.0
"""Ownership and removal of temporary failure-origin checkouts."""
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import tempfile
import time
from contextlib import contextmanager
import fcntl


OWNER = re.compile(r"\.origin-([1-9][0-9]*)-([0-9]+)-[a-z0-9_]+")
LEGACY = re.compile(r"\.origin-[a-z0-9_]+")


def process_start(pid):
    try:
        data = Path(f"/proc/{pid}/stat").read_bytes()
    except (FileNotFoundError, ProcessLookupError):
        return None
    fields = data.rpartition(b")")[2].split()
    if len(fields) <= 19 or not fields[19].isdigit():
        raise ValueError(f"invalid process stat for PID {pid}")
    return None if fields[0] == b"Z" else fields[19].decode("ascii")


def git(root, lock, *args):
    return subprocess.run(["git", *args], cwd=root, pass_fds=(lock,), capture_output=True, check=True).stdout


@contextmanager
def locked_parent(root):
    parent = Path(root) / ".worktrees"
    if parent.is_symlink():
        raise ValueError("invalid worktree directory")
    parent.mkdir(exist_ok=True)
    with open(parent / ".origin.lock", "a", opener=lambda p, f: os.open(p, f | os.O_NOFOLLOW | os.O_NONBLOCK)) as lock:
        if not stat.S_ISREG(os.fstat(lock.fileno()).st_mode):
            raise ValueError("invalid origin lock")
        fcntl.flock(lock, fcntl.LOCK_EX)
        yield parent.resolve(), lock.fileno()


def legacy_in_use(parent, directories):
    """Find users of old checkouts and owners between checkout and worker startup."""
    if not directories:
        return set()
    live = set()
    root = parent.parent
    oldest_owner = None
    boot_ns = time.time_ns() - time.clock_gettime_ns(time.CLOCK_BOOTTIME)
    ticks_per_second = os.sysconf("SC_CLK_TCK")

    def use(path):
        path = Path(path.removesuffix(" (deleted)"))
        if path.is_relative_to(parent):
            relative = path.relative_to(parent)
            if relative.parts and (directory := parent / relative.parts[0]) in directories:
                live.add(directory)

    use(os.getcwd())
    for process in Path("/proc").iterdir():
        if not process.name.isdecimal() or process.name == str(os.getpid()):
            continue
        try:
            start = process_start(process.name)
        except PermissionError:
            continue
        if start is None:
            continue
        try:
            cwd = os.readlink(process / "cwd")
        except (FileNotFoundError, ProcessLookupError, PermissionError):
            cwd = ""
        use(cwd)
        try:
            arguments = list(map(os.fsdecode, (process / "cmdline").read_bytes().split(b"\0")))
        except (FileNotFoundError, ProcessLookupError, PermissionError):
            continue
        for argument in arguments:
            use(argument)
        if (str(root / "harness/failure-origin") in arguments
                or ("harness/failure-origin" in arguments or "./harness/failure-origin" in arguments)
                and Path(cwd).is_relative_to(root)):
            started = boot_ns + int(start) * 10**9 // ticks_per_second
            oldest_owner = started if oldest_owner is None else min(oldest_owner, started)
        try:
            for fd in (process / "fd").iterdir():
                try:
                    use(os.readlink(fd))
                except (FileNotFoundError, ProcessLookupError, PermissionError):
                    continue
        except (FileNotFoundError, ProcessLookupError, PermissionError):
            continue

    # The old owner has no checkout path in its arguments or cwd while it
    # waits for git to create the tree or prepares the replay worker.
    if oldest_owner is not None:
        for directory in directories:
            try:
                changed = directory.lstat().st_ctime_ns
            except FileNotFoundError:
                continue
            else:
                if changed >= oldest_owner:
                    live.add(directory)
    return live


def cleanup(root):
    with locked_parent(root) as (parent, lock):
        registered = set()
        for field in git(root, lock, "worktree", "list", "--porcelain", "-z").split(b"\0"):
            if field.startswith(b"worktree "):
                tree = Path(os.fsdecode(field[9:]))
                if (tree.name == "main" and tree.parent.parent == parent
                        and (OWNER.fullmatch(tree.parent.name) or LEGACY.fullmatch(tree.parent.name))):
                    registered.add(tree.parent)
        directories = set(parent.iterdir()) | registered
        legacy = {directory for directory in directories if LEGACY.fullmatch(directory.name)}
        live_legacy = legacy_in_use(parent, legacy)
        for directory in directories:
            owner = OWNER.fullmatch(directory.name)
            if owner is not None:
                if process_start(owner[1]) == owner[2]:
                    continue
            elif directory not in legacy or directory in live_legacy:
                continue
            if directory.is_symlink() or (directory.exists() and not directory.is_dir()):
                raise ValueError(f"invalid origin directory: {directory.name}")
            # Git accepts removal of a missing worktree, including a locked one,
            # but rejects a partially deleted tree with no valid .git file.
            if directory.exists():
                shutil.rmtree(directory)
            if directory in registered:
                git(root, lock, "worktree", "remove", "--force", "--force", str(directory / "main"))


@contextmanager
def main_tree(root, revision):
    with locked_parent(root) as (parent, lock):
        directory = Path(tempfile.mkdtemp(dir=parent, prefix=f".origin-{os.getpid()}-{process_start(os.getpid())}-"))
        tree = directory / "main"
        try:
            git(root, lock, "worktree", "add", "--quiet", "--detach", str(tree), revision)
        except subprocess.CalledProcessError:
            # Git normally cleans failed adds. Leave the owner name for startup cleanup
            # if it was interrupted before removing its registration.
            if not tree.exists():
                directory.rmdir()
            raise
    try:
        yield tree
    finally:
        with locked_parent(root) as (_, lock):
            git(root, lock, "worktree", "remove", "--force", str(tree))
            directory.rmdir()
