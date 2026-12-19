# SPDX-License-Identifier: Apache-2.0
"""Ownership and removal of temporary failure-origin checkouts."""
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import tempfile
from contextlib import contextmanager
import fcntl


OWNER = re.compile(r"\.origin-([1-9][0-9]*)-([0-9]+)-[a-z0-9_]+")


def process_start(pid):
    try:
        fields = Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()
    except FileNotFoundError:
        return None
    return None if fields[0] == "Z" else fields[19]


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


def cleanup(root):
    with locked_parent(root) as (parent, lock):
        registered = set()
        for field in git(root, lock, "worktree", "list", "--porcelain", "-z").split(b"\0"):
            if field.startswith(b"worktree "):
                tree = Path(os.fsdecode(field[9:]))
                if tree.name == "main" and tree.parent.parent == parent and OWNER.fullmatch(tree.parent.name):
                    registered.add(tree.parent)
        for directory in set(parent.iterdir()) | registered:
            owner = OWNER.fullmatch(directory.name)
            if owner is None or process_start(owner[1]) == owner[2]:
                continue
            if directory.is_symlink() or (directory.exists() and not directory.is_dir()):
                raise ValueError(f"invalid origin directory: {directory.name}")
            if directory in registered:
                git(root, lock, "worktree", "remove", "--force", "--force", str(directory / "main"))
            if directory.exists():
                shutil.rmtree(directory)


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
