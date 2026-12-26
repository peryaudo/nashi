# SPDX-License-Identifier: Apache-2.0
"""The narrow replay of named XCTest cases and Python tests (failure-origin.md, "Narrow replay of
test cases"). A worker runs it from the checkout it replays in."""
import os
from pathlib import Path
import re
import shlex

from case_said import case_said
from check_details import (CASE_SAID, CUT, ESCAPES, PYTHON_ACCOUNT, PYTHON_COMPLETE, PYTHON_FAILED, PYTHON_ID,
                           PYTHON_RUNNER, TRACEBACK, XCTEST)
from flaky_observations import regular

# A case as XCTest names it: <Suite>.<test>, with or without the module before them.
SWIFT_NAME = re.compile(r"(?:\w+\.)+test\w*")
NO_VERDICT = "replay-cases: no verdict: "
CRASH = re.compile(r"due to signal|by signal \d|received signal|Stack dump:|Segmentation fault|Current stack trace"
                   r"|Fatal error:|(?:^|: )Killed\b|ended with status (?!1\b)-?\d")
NO_RESULT = "check-suites: the build log shows no result for the suite "
ENDED = re.compile(r"tools/build: (?:ok|tests failed) \(\d+ errors, \d+ warnings; log (.+?)\)")
COMMAND_FAILED = re.compile(r"tools/build: error: (.+) ended with status (-?\d+)$")


def is_case(name):
    """Whether a unit's name is a Swift case or a Python test that can run by itself."""
    return bool(PYTHON_ID.fullmatch(name) or SWIFT_NAME.fullmatch(name))


def selector(name):
    """The name `tools/build --only` takes for the case."""
    if match := PYTHON_ID.fullmatch(name):
        return match[2]
    return "/".join(name.split(".")[-2:])


def report_is_whole(command, report):
    """Whether the report's block of the command names all that failed: it exited 1, and nothing of
    it was cut, crashed or ended without a result."""
    end = f"make check: FAILED (status 1): {command}"
    if "$ " + command not in report or end not in report:
        return False
    block = [ESCAPES.sub("", line) for line in report[report.index("$ " + command) + 1:report.index(end)]]
    # A traceback of a Python test that check-suites named is that test's own report.
    accounted = PYTHON_ACCOUNT in block
    # A case's own message may hold what reads as a crash.
    block = [line for line in block if not line.startswith(CASE_SAID)]
    return not any(line.startswith((CUT, NO_RESULT)) or CRASH.search(line)
                   or line.startswith(TRACEBACK) and not accounted for line in block)


def judge(names, status, lines):
    """The names that failed, or the reason the log of a run of them gives no verdict."""
    python = {name for name in names if PYTHON_ID.fullmatch(name)}
    swift = {name: selector(name).split("/") for name in names if name not in python}
    failed = set()
    for name, (suite, test) in swift.items():
        ended = re.compile(rf"Test Case '(?:\w+\.)*{suite}\.{test}' (passed|failed|skipped)\b")
        results = {match[1] for line in lines if (match := ended.match(line))}
        if not results:
            return None, f"the case {name} did not end"
        if "failed" in results:
            failed.add(name)
    said = {line[len(PYTHON_FAILED):] for line in lines if line.startswith(PYTHON_FAILED)}
    if said - python:
        return None, "a Python test that was not asked for failed"
    failed |= said
    for index, line in enumerate(lines):
        if not (match := COMMAND_FAILED.match(line)):
            continue
        command, code = match.groups()
        starts = [at for at in range(index) if lines[at] == "$ " + command]
        block = lines[starts[-1]:index] if starts else []
        if code != "1":
            return None, f"a test run ended with status {code}"
        named = [PYTHON_COMPLETE] if PYTHON_RUNNER in command else XCTEST
        if not any(pattern.match(said) for said in block for pattern in named):
            return None, "a test run failed without naming a case"
    if bool(failed) != (status == 1):
        return None, "the status disagrees with the cases"
    return failed, None


def read_log(tree, output):
    """The lines of the log that the last line of tools/build names, or None."""
    logs = [match[1] for match in map(ENDED.match, output.split("\n")) if match]
    if not logs:
        return None
    log = Path(logs[-1])
    if os.path.realpath(log.parent) != os.path.realpath(tree / ".build/logs"):
        return None
    try:
        with regular(log, os.O_RDONLY, "rb") as stream:
            return ESCAPES.sub("", stream.read().decode("utf-8", errors="replace")).split("\n")
    except (OSError, ValueError):
        return None


def replay(command, names, tree, env, step):
    """Run these cases alone by the command of `make test ONLY=`. Status 0 and 1 answer as the whole
    command would for them; status 2 says why the run gave no verdict."""
    only = ",".join(dict.fromkeys(map(selector, names)))
    _, status, output = step(shlex.join(["tools/build", "--test", "--only", only]), tree, env)
    lines = read_log(tree, output) if status in (0, 1) else None
    if status == 2:
        failed, why = None, "a named case is missing"
    elif lines is None:
        failed, why = None, f"the run of the cases ended with status {status} and no log to judge"
    else:
        failed, why = judge(names, status, lines)
    if failed is None:
        return command, 2, NO_VERDICT + why + "\n"
    report = [PYTHON_ACCOUNT, *(f"check-suites: failed test case {name}" for name in sorted(failed)),
              *case_said(lines, sorted(failed))]
    return command, int(bool(failed)), "".join(line + "\n" for line in report) if failed else ""
