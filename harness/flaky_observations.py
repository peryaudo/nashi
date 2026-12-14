# SPDX-License-Identifier: Apache-2.0
"""Unit-test observations shared by failure-origin and flaky (failure-origin.md)."""
from contextlib import contextmanager
import fcntl
import json
import os
from pathlib import Path
import re
import runpy
import stat

from check_worker import unique_fields
from flaky_tests import CASE_ID, ITEM_ID

LEDGER = Path("harness/state/flaky/observations.jsonl")
TIP = re.compile(r"(?:[0-9a-f]{40}|[0-9a-f]{64})")


def eligible(root):
    return runpy.run_path(str(root / "tools/check"))["QUARANTINABLE"]


@contextmanager
def regular(path, flags, mode):
    fd = os.open(path, flags | os.O_NOFOLLOW | os.O_NONBLOCK, 0o644)
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            raise ValueError(f"{path}: expected a regular file")
        with os.fdopen(fd, mode, closefd=False) as stream:
            yield stream
    finally:
        os.close(fd)


@contextmanager
def ledger(root, writing=False):
    path = root / LEDGER
    for directory in (path.parent.parent, path.parent):
        if writing:
            directory.mkdir(exist_ok=True)
        if directory.is_symlink() or (directory.exists() and not directory.is_dir()):
            raise ValueError(f"{directory}: expected a directory")
    if not writing and not path.parent.exists():
        yield None
        return
    with regular(path.with_suffix(".lock"), os.O_CREAT | os.O_RDWR, "rb") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX if writing else fcntl.LOCK_SH)
        if writing:
            with regular(path, os.O_CREAT | os.O_RDWR | os.O_APPEND, "a+b") as stream:
                stream.seek(0)
                yield stream
        else:
            with regular(path, os.O_RDONLY, "rb") as stream:
                yield stream


def observations(stream):
    seen = set()
    if stream is None:
        return
    for number, line in enumerate(stream, 1):
        try:
            row = json.loads(line, object_pairs_hook=unique_fields)
            if (set(row) != {"time_ns", "item", "branch", "main", "command", "case"}
                    or type(row["time_ns"]) is not int or not 0 < row["time_ns"] < 2**63
                    or not ITEM_ID.fullmatch(row["item"])
                    or not all(TIP.fullmatch(row[key]) for key in ("branch", "main"))
                    or not row["command"] or any(c in row["command"] for c in "\r\n\t\0")
                    or not CASE_ID.fullmatch(row["case"]) or not line.endswith(b"\n")):
                raise ValueError("invalid fields")
            identity = tuple(row[key] for key in ("time_ns", "item", "command", "case"))
            if identity in seen:
                raise ValueError("duplicate landing and test")
            seen.add(identity)
        except (KeyError, TypeError, ValueError) as error:
            raise ValueError(f"{LEDGER}:{number}: {error}") from error
        yield identity, row


def record(root, item, branch, main, time_ns, varying):
    if not varying:
        return
    commands = eligible(root)
    units = {(unit[0], unit[1]) for unit in varying
             if len(unit) == 2 and unit[0] in commands and CASE_ID.fullmatch(unit[1])}
    if not units:
        return
    with ledger(root, writing=True) as stream:
        previous = {identity for identity, _ in observations(stream)}
        for command, case in sorted(units):
            if (time_ns, item, command, case) not in previous:
                row = dict(time_ns=time_ns, item=item, branch=branch, main=main,
                           command=command, case=case)
                stream.write((json.dumps(row) + "\n").encode())
