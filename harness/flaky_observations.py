# SPDX-License-Identifier: Apache-2.0
"""Unit-test observations shared by failure-origin and flaky (failure-origin.md)."""
from contextlib import contextmanager
import fcntl
import json
import os
from pathlib import Path
import re
import subprocess
import stat
import tempfile

from check_worker import unique_fields
from flaky_tests import CASE_ID, ITEM_ID

LEDGER = Path("harness/state/flaky/observations.jsonl")
TIP = re.compile(r"(?:[0-9a-f]{40}|[0-9a-f]{64})")


def eligible(root):
    check = root / "tools/check"
    if check.is_symlink() or not check.is_file():
        raise ValueError(f"{check}: expected a regular file")
    result = subprocess.run([str(check), "--flaky-commands"], cwd=root,
                            capture_output=True, text=True)
    if result.returncode:
        raise ValueError(f"tools/check --flaky-commands exited {result.returncode}: {result.stderr.strip()}")
    commands = json.loads(result.stdout)
    if (not isinstance(commands, list) or not commands
            or any(not isinstance(command, str) or not command or any(c in command for c in "\r\n\t\0")
                   for command in commands)
            or len(set(commands)) != len(commands)):
        raise ValueError("tools/check --flaky-commands: invalid command list")
    return set(commands)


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
        fcntl.flock(lock, fcntl.LOCK_EX)
        if writing:
            with regular(path, os.O_CREAT | os.O_RDWR | os.O_APPEND, "a+b") as stream:
                stream.seek(0)
                yield stream
        else:
            with regular(path, os.O_RDONLY, "rb") as stream:
                yield stream


def observations(stream):
    rows = {}
    problem = None
    if stream is None:
        return rows, problem
    for number, line in enumerate(stream, 1):
        try:
            row = json.loads(line, object_pairs_hook=unique_fields)
            if (not isinstance(row, dict)
                    or set(row) != {"time_ns", "item", "branch", "main", "command", "case"}
                    or type(row["time_ns"]) is not int or not 0 < row["time_ns"] < 2**63
                    or not ITEM_ID.fullmatch(row["item"])
                    or not all(TIP.fullmatch(row[key]) for key in ("branch", "main"))
                    or not isinstance(row["command"], str) or not row["command"]
                    or any(c in row["command"] for c in "\r\n\t\0")
                    or not CASE_ID.fullmatch(row["case"]) or not line.endswith(b"\n")):
                raise ValueError("invalid fields")
            identity = tuple(row[key] for key in ("time_ns", "item", "command", "case"))
            if identity in rows:
                raise ValueError("duplicate landing and test")
            rows[identity] = row
        except (TypeError, ValueError, RecursionError) as error:
            if problem is None:
                problem = f"{LEDGER}:{number}: {error}"
    return rows, problem


def write_rows(stream, rows):
    for row in rows:
        stream.write((json.dumps(row) + "\n").encode())


def repair(root, rows, problem):
    # The caller holds the sibling lock across replacement.
    path = root / LEDGER
    with tempfile.TemporaryDirectory(dir=path.parent, prefix=".repair-") as directory:
        clean = Path(directory) / path.name
        with clean.open("wb") as stream:
            write_rows(stream, rows)
            stream.flush()
            os.fsync(stream.fileno())
        clean.replace(path)
    raise ValueError(f"{problem}; repaired ledger by removing invalid records")


def history(root):
    with ledger(root) as stream:
        rows, problem = observations(stream)
        if problem is not None:
            repair(root, rows.values(), problem)
    return rows.values()


def record(root, item, branch, main, time_ns, varying):
    if not varying:
        return
    commands = eligible(root)
    units = {(unit[0], unit[1]) for unit in varying
             if len(unit) == 2 and unit[0] in commands and CASE_ID.fullmatch(unit[1])}
    if not units:
        return
    with ledger(root, writing=True) as stream:
        previous, problem = observations(stream)
        pending = [dict(time_ns=time_ns, item=item, branch=branch, main=main,
                        command=command, case=case)
                   for command, case in sorted(units)
                   if (time_ns, item, command, case) not in previous]
        if problem is not None:
            repair(root, [*previous.values(), *pending], problem)
        write_rows(stream, pending)
