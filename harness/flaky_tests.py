# SPDX-License-Identifier: Apache-2.0
"""Test quarantine list shared by tools/check and lint-integrity (check-signature.md)."""
import os
from pathlib import Path
import re
import stat
import subprocess

from check_details import CHECKED_SUITE, details, SUITE_FAILURE, SWIFT_CASE

LIST = "harness/flaky-tests.txt"
VALIDATE = "tools/check --validate-flaky-list"
HOOK_PATH = re.compile(r"(?:^|[ /])(?:\.claude/hooks/|harness/git-hooks/|harness/tests/test_dispatch\.py(?: |$))")
CASE_ID = re.compile(r"(?:\w+(?:\.\w+)+|\w+ \(\w+(?:\.\w+)+\))")
ITEM_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.+-]*/[A-Za-z0-9][A-Za-z0-9_.+-]*")


def parse(raw, eligible, label=LIST):
    if (raw and not raw.endswith(b"\n")) or b"\0" in raw or b"\r" in raw:
        raise ValueError(f"{label}: expected UTF-8 lines ending in newlines")
    entries = set()
    seen = set()
    for number, line in enumerate(raw.decode("utf-8").split("\n"), 1):
        if not line or line.startswith("#"):
            continue
        fields = line.split("\t")
        where = f"{label}:{number}"
        if len(fields) != 3 or not CASE_ID.fullmatch(fields[1]):
            raise ValueError(f"{where}: expected command, test id and repair item id separated by tabs")
        command, case, repair = fields
        if not ITEM_ID.fullmatch(repair):
            raise ValueError(f"{where}: invalid repair item id: {repair!r}")
        if command not in eligible:
            raise ValueError(f"{where}: command cannot be quarantined: {command}")
        if SWIFT_CASE.fullmatch(case):
            raise ValueError(f"{where}: the case that runs the Python tests cannot be quarantined: {case}")
        if (command, case) in seen:
            raise ValueError(f"{where}: duplicate command and test id: {command}: {case}")
        seen.add((command, case))
        entries.add((command, case, repair))
    return entries


def read(root, eligible):
    path = Path(root, LIST)
    if path.parent.is_symlink():
        raise ValueError(f"{LIST}: expected a regular file in harness/")
    fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    with os.fdopen(fd, "rb") as stream:
        if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
            raise ValueError(f"{LIST}: expected a regular file")
        return parse(stream.read(), eligible)


def check_changes(root, entries, eligible):
    def git(*args):
        return subprocess.check_output(["git", "-C", root, *args])

    branch = git("rev-parse", "--abbrev-ref", "HEAD").decode().strip()
    if branch == "main":
        return
    base = git("merge-base", "refs/heads/main", "HEAD").decode().strip()
    listing = git("ls-tree", base, "--", LIST)
    if not listing and branch == "item/harness_flaky-list" and not entries:
        return
    if not listing.startswith((b"100644 blob ", b"100755 blob ")):
        raise ValueError(f"{base}:{LIST}: expected a regular file")
    baseline = parse(git("cat-file", "blob", f"{base}:{LIST}"), eligible, f"{base}:{LIST}")
    if added := sorted(entries - baseline):
        command, case, _ = added[0]
        raise ValueError(f"{LIST}: only main may add an entry: {command}: {case}")
    for command, case, repair in sorted(baseline - entries):
        if branch != "item/" + repair.replace("/", "_"):
            raise ValueError(f"{LIST}: only {repair} may remove the entry: {command}: {case}")


def _git(root, *args):
    return subprocess.run(["git", "-C", root, *args], check=True, capture_output=True).stdout


def _committed(root, commit, eligible):
    if not _git(root, "ls-tree", commit, "--", LIST).startswith((b"100644 blob ", b"100755 blob ")):
        raise ValueError(f"{commit}:{LIST}: expected a regular file")
    return parse(_git(root, "cat-file", "blob", f"{commit}:{LIST}"), eligible, f"{commit}:{LIST}")


def listed_on_main(root, eligible):
    """The entries of main's list, but those the branch at `root` is itself to repair."""
    branch = _git(root, "rev-parse", "--abbrev-ref", "HEAD").decode().strip()
    if branch == "main":
        return set()
    main = _git(root, "rev-parse", "refs/heads/main").decode().strip()
    return {entry for entry in _committed(root, main, eligible) if branch != "item/" + entry[2].replace("/", "_")}


def listed_since(root, eligible):
    """The entries that main has added since the branch left it, but those of the branch's own repair.

    A check may run for an hour: a case that main lists meanwhile is no failure of the branch."""
    listed = listed_on_main(root, eligible)
    if not listed:
        return listed
    base = _git(root, "merge-base", "refs/heads/main", "HEAD").decode().strip()
    return listed - _committed(root, base, eligible)


def quarantined(command, status, output, entries):
    if status != 1:
        return set()
    listed = {case for test_command, case, _ in entries if test_command == command}
    if not listed:
        return set()
    lines = output.split("\n")
    # Missing, empty or skipped suites still fail, whatever cases they name.
    if any(CHECKED_SUITE.match(line) and not SUITE_FAILURE.match(line) for line in lines):
        return set()
    cases = details(command, [line for line in lines if not SUITE_FAILURE.match(line)], False)
    # So do failed suites that do not identify a failing case of their own.
    suites = {match[1] for line in lines if (match := SUITE_FAILURE.match(line))}
    if cases <= listed and all(any(case.rsplit(".", 1)[0].split(".")[-1] == suite
                                  for case in cases if " (" not in case) for suite in suites):
        return cases
    return set()
