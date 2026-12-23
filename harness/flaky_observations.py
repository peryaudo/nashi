# SPDX-License-Identifier: Apache-2.0
"""Unit-test and probe observations shared by failure-origin and flaky (failure-origin.md)."""
from contextlib import ExitStack, contextmanager
import fcntl
import json
import os
from pathlib import Path
import re
import subprocess
import stat
import tempfile

from check_details import AREA, AREA_FAILED, PROBE as PROBE_FAILURE, REDACTED_PROBE, details
from check_worker import unique_fields
from flaky_tests import CASE_ID, ITEM_ID

LEDGER = Path("harness/state/flaky/observations.jsonl")
TIP = re.compile(r"(?:[0-9a-f]{40}|[0-9a-f]{64})")


def eligible(root, option="--flaky-commands"):
    check = root / "tools/check"
    if check.is_symlink() or not check.is_file():
        raise ValueError(f"{check}: expected a regular file")
    result = subprocess.run([str(check), option], cwd=root,
                            capture_output=True, text=True)
    if result.returncode:
        raise ValueError(f"tools/check {option} exited {result.returncode}: {result.stderr.strip()}")
    commands = json.loads(result.stdout)
    if (not isinstance(commands, list) or not commands
            or any(not isinstance(command, str) or not command or any(c in command for c in "\r\n\t\0")
                   for command in commands)
            or len(set(commands)) != len(commands)):
        raise ValueError(f"tools/check {option}: invalid command list")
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
def ledger(root, writing=False, missing_ok=False):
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
            with ExitStack() as stack:
                try:
                    stream = stack.enter_context(regular(path, os.O_RDONLY, "rb"))
                except FileNotFoundError:
                    if not missing_ok:
                        raise
                    stream = None
                yield stream


PROBE = re.compile(rf"{AREA}/[A-Za-z0-9_]+")
SOURCES = {"landing", "nightly", "conform", "confirm"}


def identity_of(row):
    if (not isinstance(row, dict) or type(row.get("time_ns")) is not int
            or not 0 < row["time_ns"] < 2**63):
        raise ValueError("invalid fields")
    if "area" in row:
        fields = {"time_ns", "source", "area"}
        if row["source"] == "landing" and "probe" in row:
            fields.add("probe")
            if not PROBE.fullmatch(row["probe"]) or row["probe"].rsplit("/", 1)[0] != row["area"]:
                raise ValueError("invalid public probe")
        if (set(row) != fields or row["source"] not in SOURCES
                or not re.fullmatch(AREA, row["area"])):
            raise ValueError("invalid probe observation")
        return tuple(row[key] for key in sorted(fields))
    if (set(row) != {"time_ns", "item", "branch", "main", "command", "case"}
            or not ITEM_ID.fullmatch(row["item"])
            or not all(TIP.fullmatch(row[key]) for key in ("branch", "main"))
            or not isinstance(row["command"], str) or not row["command"]
            or any(c in row["command"] for c in "\r\n\t\0")
            or not CASE_ID.fullmatch(row["case"])):
        raise ValueError("invalid fields")
    return tuple(row[key] for key in ("time_ns", "item", "command", "case"))


def observations(stream):
    rows = {}
    problem = None
    if stream is None:
        return rows, problem
    for number, line in enumerate(stream, 1):
        try:
            row = json.loads(line, object_pairs_hook=unique_fields)
            if not line.endswith(b"\n"):
                raise ValueError("invalid fields")
            identity = identity_of(row)
            if identity in rows:
                raise ValueError("duplicate observation" if "area" in row else "duplicate landing and test")
            rows[identity] = row
        except (KeyError, TypeError, ValueError, RecursionError) as error:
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


def append(root, rows):
    if not rows:
        return
    with ledger(root, writing=True) as stream:
        previous, problem = observations(stream)
        pending = [row for row in rows if identity_of(row) not in previous]
        if problem is not None:
            repair(root, [*previous.values(), *pending], problem)
        write_rows(stream, pending)


def probe_areas(lines):
    areas = {}
    for line in lines:
        if match := REDACTED_PROBE.fullmatch(line):
            if re.fullmatch(AREA, match[1]):
                areas[match[2]] = match[1]
        elif match := AREA_FAILED.fullmatch(line) or PROBE_FAILURE.match(line):
            if re.fullmatch(AREA, match[1]):
                areas[match[1]] = match[1]
    return areas


def landing_rows(root, item, branch, main, time_ns, varying, commands):
    tested = (eligible(root, "--observation-commands")
              if any(len(unit) == 2 and CASE_ID.fullmatch(unit[1]) for unit in varying) else set())
    area_units = {command: probe_areas(lines) for command, lines in commands.items()
                  if command.split()[0] == "tools/conform"}
    unnamed = {command for command, lines in commands.items() if not details(command, lines, False)}
    rows, unobserved = [], []
    for unit in varying:
        command = unit[0]
        if len(unit) == 1 or command in unnamed:
            unobserved.append(dict(unit=unit, reason="failure has no case or probe identifier"))
            continue
        name = unit[1]
        if command in tested and CASE_ID.fullmatch(name):
            rows.append(dict(time_ns=time_ns, item=item, branch=branch, main=main,
                             command=command, case=name))
        elif command in area_units and PROBE.fullmatch(name):
            rows.append(dict(time_ns=time_ns, source="landing", area=name.rsplit("/", 1)[0], probe=name))
        elif area := area_units.get(command, {}).get(name):
            rows.append(dict(time_ns=time_ns, source="landing", area=area))
        else:
            if command in area_units:
                reason = "conformance failure does not identify a probe area"
            elif not CASE_ID.fullmatch(name):
                reason = "failure does not identify a valid test case"
            else:
                reason = "command is outside the observation command list"
            unobserved.append(dict(unit=unit, reason=reason))
    # Multiple holdout failure units can collapse to the same area on one landing.
    return list({identity_of(row): row for row in rows}.values()), unobserved


def record_areas(root, time_ns, source, areas):
    append(root, [dict(time_ns=time_ns, source=source, area=area) for area in sorted(set(areas))])
