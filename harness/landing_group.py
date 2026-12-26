# SPDX-License-Identifier: Apache-2.0
"""Landings that wait in line and are built once (harness/land-result.md, "Groups"; ADR-0373).

A waiting landing offers its tip; the holder of the line replays the offered tips on one another in
a worktree of its own, builds the top there and fast-forwards main to it. Before the fast-forward it
writes what each item's commit is; whether main holds that commit says whether the item landed.
Files of one version, in .git/nashi-group/: offer-<ticket>.json and merged-<slug>.json.
"""
import fcntl
import json
import os
from pathlib import Path
import shlex
import shutil
import subprocess

# How many landings the holder takes along at most.
MOST = 3
TREE = os.path.join(".worktrees", "_land-group")
OFFER = dict(item=str, tip=str)
MERGED = dict(item=str, tip=str, commit=str, top=str, built=str, items=list, since=float, built_s=float)


class GroupError(Exception):
    """A file of the group, or its worktree, is not what it has to be."""


def directory(root):
    return Path(root, ".git", "nashi-group")


def git(where, *args, statuses=(0,)):
    done = subprocess.run(["git", "-C", str(where), *args], capture_output=True, text=True, errors="replace")
    if done.returncode not in statuses:
        raise GroupError(f"git {args[0]} failed (exit {done.returncode}): {done.stderr.strip()[-500:]}")
    return done


def write(path, value):
    path.parent.mkdir(exist_ok=True)
    temporary = path.with_name("." + path.name)
    temporary.write_text(json.dumps(value), encoding="utf-8")
    os.replace(temporary, path)


def read(path, fields):
    """The object in the file, or None where there is none."""
    try:
        if path.is_symlink() or (path.exists() and not path.is_file()):
            raise ValueError("not a regular file")
        value = json.loads(path.read_text(encoding="utf-8"))
        if (not isinstance(value, dict) or set(value) != set(fields)
                or any(type(value[key]) is not kind for key, kind in fields.items())):
            raise ValueError("not the fields of its kind")
    except FileNotFoundError:
        return None
    except (OSError, ValueError) as error:
        raise GroupError(f"{path}: {error}") from error
    return value


def offer_path(root, ticket):
    return directory(root) / f"offer-{ticket}.json"


def merged_path(root, item):
    return directory(root) / f"merged-{item.replace('/', '_')}.json"


def offer(root, ticket, item, tip):
    write(offer_path(root, ticket), dict(item=item, tip=tip))


def offered(root, ticket):
    """What the landing of the ticket offers. None: it lands alone."""
    return read(offer_path(root, ticket), OFFER)


def withdraw(root, ticket):
    offer_path(root, ticket).unlink(missing_ok=True)


def note(root, record):
    write(merged_path(root, record["item"]), record)


def forget(root, item):
    merged_path(root, item).unlink(missing_ok=True)


def merged(root, item, tip=None):
    """The record of the item if main holds its commit, and the record is of `tip` when given."""
    record = read(merged_path(root, item), MERGED)
    if record is None or (tip is not None and record["tip"] != tip):
        return None
    # A commit that never reached main may be gone by now.
    if git(root, "cat-file", "-e", record["commit"] + "^{commit}", statuses=(0, 1, 128)).returncode:
        return None
    held = git(root, "merge-base", "--is-ancestor", record["commit"], "refs/heads/main", statuses=(0, 1))
    return None if held.returncode else record


def prune(root, tickets, own):
    """Removes the offers of tickets that are gone and the records of worktrees that are gone."""
    for path in directory(root).glob("offer-*.json"):
        ticket = path.name.removeprefix("offer-").removesuffix(".json")
        if ticket != own and not (Path(tickets) / ticket).exists():
            path.unlink(missing_ok=True)
    for path in directory(root).glob("merged-*.json"):
        slug = path.name.removeprefix("merged-").removesuffix(".json")
        if not Path(root, ".worktrees", slug).is_dir():
            path.unlink(missing_ok=True)


def lock_path(root):
    return os.path.join(root, ".git", "nashi-group.lock")


def free(root):
    """Whether no build of an earlier group still runs in the worktree, as one of a killed holder can."""
    with open(lock_path(root), "a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return False
    return True


def locked(root, command):
    """The shell command under the lock that `free` looks at, which all it starts keeps."""
    return f"exec 8>>{shlex.quote(lock_path(root))} && flock -n 8 && {command}"


def checkout(root, commit):
    """The worktree of the group with a clean detached HEAD at the commit; its ignored .build stays."""
    tree = os.path.join(root, TREE)
    if os.path.islink(tree) or (os.path.lexists(tree) and not os.path.isdir(tree)):
        raise GroupError(f"{tree}: not a directory")
    if os.path.isfile(os.path.join(tree, ".git")):
        try:
            # Only the holder of the line runs git here, so a lock of the index is a killed one's.
            for name in ("rebase-merge", "rebase-apply"):
                if os.path.lexists(git(tree, "rev-parse", "--path-format=absolute", "--git-path",
                                       name).stdout.rstrip("\n")):
                    raise GroupError("a rebase was left in it")
            index = git(tree, "rev-parse", "--path-format=absolute", "--git-path", "index.lock").stdout.rstrip("\n")
            Path(index).unlink(missing_ok=True)
            git(tree, "checkout", "-q", "-f", "--detach", commit)
            if not git(tree, "status", "--porcelain", "--untracked-files=all").stdout:
                return tree
        except GroupError:
            pass  # made anew below
    if os.path.isdir(tree):
        shutil.rmtree(tree)
    git(root, "worktree", "prune")
    git(root, "worktree", "add", "-q", "--detach", tree, commit)
    return tree
