# SPDX-License-Identifier: Apache-2.0
"""A failed check that a landing may go on with once main lists all that failed
(check-signature.md, "Check run record"; land-result.md, "A failed check that is continued").

tools/check writes the run record of a whole check, harness/land keeps it beside the worktree."""
import hashlib
import json
import os
from pathlib import Path

from check_details import CUT
import flaky_tests

# Relative to the worktree.
RUN = ".build/check-run.json"
# In the worktree's git directory, which workers do not write and which goes with the worktree.
KEPT = "nashi-listed.json"


def _write(path, value):
    path = Path(path)
    temporary = path.with_name(path.name + ".new")
    temporary.write_text(json.dumps(value), encoding="utf-8")
    os.replace(temporary, path)


def _read(path, fields):
    """The record at `path`, or None where there is none. Raises ValueError on anything else."""
    path = Path(path)
    if not os.path.lexists(path):
        return None
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"{path.name}: not a regular file")
    record = json.loads(path.read_text(encoding="utf-8"))
    if (not isinstance(record, dict) or set(record) != {"version", *fields} or type(record["version"]) is not int
            or record["version"] != 1 or any(type(record[key]) is not kind for key, kind in fields.items())
            or not record["failed"] or not all(isinstance(command, str) for command in record["failed"])
            or len(set(record["failed"])) != len(record["failed"])):
        raise ValueError(f"{path.name}: not a record of version 1")
    return record


def drop_run(wt):
    Path(wt, RUN).unlink(missing_ok=True)


def write_run(wt, failed):
    """Only for a check in which every phase and command that had to run ran to its verdict."""
    _write(Path(wt, RUN), dict(version=1, failed=failed))


def keep(path, wt, report, tip, built):
    """Keeps the failed check of `tip` at `path`; False where it was not a whole one."""
    run = _read(Path(wt, RUN), dict(failed=list))
    if run is None:
        return False
    _write(path, dict(version=1, failed=run["failed"], tip=tip, built=built,
                      report=hashlib.sha256(Path(report).read_bytes()).hexdigest()))
    return True


def take(path):
    """The kept check, which serves one time, or None."""
    try:
        return _read(path, dict(failed=list, tip=str, built=str, report=str))
    finally:
        if os.path.lexists(path):
            os.unlink(path)


def refusal(record, report, tip, entries):
    """Why the landing of `tip` cannot go on with the kept check, or None.

    `entries` are what main lists by now, but those the item itself repairs."""
    if record["tip"] != tip:
        return "the worktree's commit changed since the check"
    said = Path(report).read_bytes()
    if hashlib.sha256(said).hexdigest() != record["report"]:
        return "the report changed since the check"
    lines = said.decode("utf-8", errors="surrogateescape").split("\n")
    if "make check: FAILED: " + "; ".join(record["failed"]) not in lines:
        return "the report is not whole"
    if any(line.startswith(CUT) for line in lines):
        return "the report is cut"
    for command in record["failed"]:
        header, end = "$ " + command, f"make check: FAILED (status 1): {command}"
        if header not in lines or end not in lines[lines.index(header):]:
            return f"not a failure of named cases: {command}"
        start = lines.index(header)
        block = lines[start + 1:lines.index(end, start)]
        if not flaky_tests.quarantined(command, 1, "\n".join(block), entries):
            return f"main does not list every failure of {command}"
    return None
