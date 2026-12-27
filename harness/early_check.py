# SPDX-License-Identifier: Apache-2.0
"""Landing-only failed-check handoff. See land-result.md, "Checks ended for an item fault"."""
import json
import math
import os
from pathlib import Path
import re
import subprocess
import shlex
import stat
from threading import Event, Lock

from check_details import (CHECK_SUITES, CONFORM_SELFTEST, FUZZ_SELFTEST, PYTHON_ID, UNITTEST, XCTEST, details, error_line,
                           failed_output, lint_lines, steady)
from holdout_names import HoldoutNames
from work_cpu import unique

MAX_ENDS = 2
STATE = "NASHI_LANDING_CHECK_STATE"
SIGNAL = "NASHI_LANDING_CHECK_SIGNAL"
PYTHON_FILE = re.compile(r"(?:[A-Za-z0-9_-]+/)+test_\w+\.py")
DISCOVERY_ROOTS = {
    CONFORM_SELFTEST: ("tools/comparator", "conformance/ProbeKit/Linux", "conformance/verification"),
    FUZZ_SELFTEST: ("fuzz/minimize/tests",),
}
# These rules print diagnostics about tree entries. Other --check tools can
# mention unrelated paths as context for an error.
PATH_RULES = {"tools/lint-integrity", "tools/license-check", "tools/claudemd-check",
              "tools/readme-check", "harness/adr-purpose", "tools/api-docs-check --check"}
PYTHON_PATH_RULES = {"harness/tests/test_hang_limits.py", "harness/tests/test_record_files.py"}
ENDED = "make check: ended early for an item fault"


def read(path):
    with open(path, opener=lambda name, flags: os.open(name, flags | os.O_NOFOLLOW | os.O_NONBLOCK),
              encoding="utf-8") as stream:
        if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
            raise ValueError(f"{path}: expected a regular file")
        return json.load(stream, object_pairs_hook=unique)


def read_notice(path):
    notice = read(path)
    if (not isinstance(notice, dict) or set(notice) != {"version", "command", "body", "reason", "unit", "pending"}
            or type(notice["version"]) is not int or notice["version"] != 1 or not isinstance(notice["body"], str)
            or not isinstance(notice["pending"], list)
            or any(not isinstance(field, str) or not field or len(field.splitlines()) != 1 or "\0" in field
                   for field in [notice["command"], notice["reason"], notice["unit"], *notice["pending"]])
            or len(set(notice["pending"])) != len(notice["pending"])):
        raise ValueError(f"{path}: invalid early check result")
    return notice


def write(path, value):
    pending = Path(path).with_suffix(".pending")
    with pending.open("x", encoding="utf-8") as stream:
        json.dump(value, stream)
    pending.replace(path)


def state():
    path = os.environ.get(STATE)
    if not path:
        return None, 0, set()
    try:
        value = read(path)
    except FileNotFoundError:
        return path, 0, set()
    if (not isinstance(value, dict) or set(value) != {"version", "ends", "units"}
            or type(value["version"]) is not int or value["version"] != 1 or type(value["ends"]) is not int
            or not 0 <= value["ends"] <= MAX_ENDS or not isinstance(value["units"], list)
            or any(not isinstance(unit, list) or len(unit) not in (1, 2)
                   or any(not isinstance(field, str) or not field or len(field.splitlines()) != 1
                          for field in unit) for unit in value["units"])):
        raise ValueError(f"{path}: invalid landing check record")
    units = set(map(tuple, value["units"]))
    if len(units) != len(value["units"]):
        raise ValueError(f"{path}: duplicate landing check unit")
    return path, value["ends"], units


def preland_cpu_path():
    if path := os.environ.get(STATE):
        return Path(path).with_name(Path(path).name + ".preland.json")
    return None


def preland_cpu():
    path = preland_cpu_path()
    if path is None:
        return None
    try:
        value = read(path)
    except FileNotFoundError:
        return None
    if type(value) is not float or not math.isfinite(value) or value < 0:
        raise ValueError(f"{path}: invalid pre-landing processor seconds")
    return value


def can_end(ends):
    return ends < MAX_ENDS


def save(ends, units):
    path = os.environ.get(STATE)
    if path:
        write(path, dict(version=1, ends=ends, units=sorted(units)))


def python_file(command):
    args = shlex.split(command)
    if args[:1] != ["python3"]:
        return None
    return next((arg for arg in args[1:] if PYTHON_FILE.fullmatch(arg)), None)


def swift_suites(tree, changed, output):
    paths = sorted(path for path in changed if path.endswith(".swift") and
                   "Tests" in Path(path).parts[:-1] and (Path(tree) / path).is_file())
    if not paths:
        return set()
    # XCTest assertion diagnostics already associate the source path with the suite.
    found = set()
    for line in output.splitlines():
        match = XCTEST[1].match(line)
        if match and any(line.startswith((path + ":", os.path.join(tree, path) + ":")) for path in paths):
            found.add(match[1].split(".")[-2])
    # A failed case can have no assertion location (for example, from a helper).
    # Use the same SwiftSyntax report as the integrity judge to identify its suite.
    failures = details("conformance/ProbeKit/check-suites Tests", output.splitlines(), False)
    remaining = {case.split(".")[-2] for case in failures if re.fullmatch(r"(?:\w+\.)+test\w*", case)} - found
    if not remaining:
        return found
    try:
        done = subprocess.run(["tools/lint-integrity", "--xctest-suites", *paths], cwd=tree,
                              capture_output=True, text=True, errors="replace")
        if done.returncode != 0 or done.stderr:
            raise ValueError(f"status {done.returncode}: {done.stderr.strip()[-2000:]}")
        suites = json.loads(done.stdout)
        if (not isinstance(suites, list) or not all(isinstance(name, str) and name for name in suites)
                or suites != sorted(set(suites))):
            raise ValueError("invalid XCTest suite names")
    except (OSError, ValueError) as error:
        print(f"make check: could not identify changed XCTest suites: {error}", flush=True)
        return found
    return found | set(suites)


def missing_unittest(case):
    return "(unittest.loader._FailedTest." in case


def unresolved_selector(output):
    return any(missing_unittest(match[1]) for line in output.splitlines() if (match := UNITTEST.fullmatch(line)))


def discovered_case_paths(command, case, tree):
    if command not in DISCOVERY_ROOTS:
        return []
    match = re.fullmatch(r"(\w+) \(([\w.]+)\.\w+\.\1\)", case)
    if not match:
        return []
    relative = match[2].replace(".", "/") + ".py"
    return [path for root in DISCOVERY_ROOTS[command]
            if PYTHON_FILE.fullmatch(path := f"{root}/{relative}") and (Path(tree) / path).is_file()]


def own_test(command, case, changed, tree):
    if path := python_file(command):
        return (path in changed and not missing_unittest(case)
                and bool(UNITTEST.fullmatch("FAIL: " + case)))
    if command in DISCOVERY_ROOTS:
        paths = discovered_case_paths(command, case, tree)
        return len(paths) == 1 and paths[0] in changed
    if not CHECK_SUITES.fullmatch(command):
        return False
    if match := PYTHON_ID.fullmatch(case):
        module = match[2].split(".")[0]
        return f"Tests/NashiBuildTests/{module}.py" in changed
    return False


def unittest_selector(case):
    match = re.fullmatch(r"\w+ \([\w.]*\.(\w+\.\w+)\)", case)
    return match[1] if match else None


def reason(command, case, changed, suites, previous, tree, output):
    if missing_unittest(case):
        return None
    if own_test(command, case, changed, tree):
        return "changed Python test"
    if CHECK_SUITES.fullmatch(command) and re.fullmatch(r"(?:\w+\.)+test\w*", case):
        if case.split(".")[-2] in suites:
            return "changed XCTest suite"
    if command in PATH_RULES and lint_lines(command, False):
        # Match a path with boundaries, so a similarly named unchanged file cannot qualify.
        paths = (form for path in changed for form in (path, "./" + path, os.path.join(tree, path)))
        if any(re.search(r"(?<![\w./-])" + re.escape(path) + r"(?![\w./-])", case) for path in paths):
            return "tree rule names a changed path"
    if python_file(command) in PYTHON_PATH_RULES:
        for path in changed:
            forms = (path, "./" + path, os.path.join(tree, path))
            if any(re.search(r"(?<![\w./-])" + re.escape(form) + r":\d+:", output) for form in forms):
                return "tree rule names a changed path"
    if (command, case) in previous:
        return "failure-origin assigned this unit to the item at its last failed landing"
    return None


class Check:
    def __init__(self, tree, changed, planned, entries, previous, signal):
        self.tree = tree
        self.changed = set(changed)
        self.pending = set(planned)
        self.entries = entries
        self.previous = previous
        self.signal = signal
        self.lock = Lock()
        self.ended = Event()

    def report(self, result, latest, partial=False, suite_output=None):
        command, status, output = result
        suites = (swift_suites(self.tree, self.changed, output if suite_output is None else suite_output)
                  if status == 1 and CHECK_SUITES.fullmatch(command) else set())
        with self.lock:
            if not partial:
                self.pending.discard(command)
            if self.ended.is_set() or status != 1:
                return
            names = details(command, output.splitlines(), False)
            if not names and any(unit[0] == command for unit in self.previous):
                held = HoldoutNames(self.tree)
                lines = [line for line in output.splitlines() if not held.named(line)]
                if not lint_lines(command, False) and (line := error_line(lines)):
                    names = {steady(line)}
                elif (command,) in self.previous:
                    names = {None}
            candidates = [(case, reason(command, case, self.changed, suites, self.previous, self.tree, output)
                           if case is not None
                           else "failure-origin assigned this command to the item at its last failed landing")
                          for case in sorted(names)]
            if not any(why for _, why in candidates):
                return
            # Main can list a case after this worktree began its check.
            late = latest()
            if late is None:
                return
            entries = self.entries | late
            blocked = {case for cmd, case, _ in entries if cmd == command}
            for case, why in candidates:
                if not why or case in blocked:
                    continue
                held = HoldoutNames(self.tree)
                if (case is not None and held.named(case)) or held.named(command):
                    continue
                body = failed_output(command, output, held)
                write(self.signal, dict(version=1, command=command, body=body, reason=why,
                                        unit=case or command, pending=sorted(map(held.safe, self.pending))))
                self.ended.set()
                return
