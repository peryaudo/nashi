# SPDX-License-Identifier: Apache-2.0
"""What a failed check says of the kind of build (harness/build-kinds.md).

After a failure the failed public probes and the failed cases check-suites named run once more
with the build of a Work step. Those the rerun shows passing fail by the kind of build and are
named; holdout probes, which no Work step runs, never are. A case listed as flaky runs no more.
"""
import os
import re
import subprocess

import build_kind
from check_details import CHECK_SUITES, CHECKED_CASE, PYTHON_COMPLETE, PYTHON_FAILED, PYTHON_ID, PYTHON_RUNNER

PROBE_NAME = r"([A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*)/([A-Za-z0-9_][A-Za-z0-9_.-]*)"
# The results of tools/conform that fail a check, and the one that shows a probe passing.
PROBE_FAILED = re.compile(r"^(?:FAIL|TRAP|NO_GOLDEN) %s$" % PROBE_NAME, re.M)
PROBE_PASSED = re.compile(r"^PASS %s$" % PROBE_NAME, re.M)
SWIFT_NAME = re.compile(r"(?:\w+\.)*?(\w+)\.(test\w*)")
XCTEST_PASSED = re.compile(r"^Test Case '(?:\w+\.)*?(\w+)\.(test\w*)' passed ", re.M)
BUILD_LOG = re.compile(r"^tools/build: .*\(\d+ errors, \d+ warnings; log ([^)]+)\)", re.M)
PREFIX = "make check: passes with the build of a Work step: "
UNJUDGED = "make check: not told apart by the kind of build: "
RUN_SECONDS = 3600


def run(wt, command):
    """(status, output) of `command` under harness/limited with the Work kind."""
    env = dict(os.environ, **{build_kind.VARIABLE: build_kind.WORK})
    done = subprocess.run(["harness/limited", "bash", "-c", ". harness/env.sh && exec " + command], cwd=wt, env=env,
                          stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                          errors="replace", timeout=RUN_SECONDS)
    return done.returncode, done.stdout


def failures(results, listed=frozenset()):
    """(public probes, Python tests as check-suites names them, Swift cases as <Suite>/<test>)
    that the failed commands of a check name, but those `listed` as (command, case)."""
    probes, python, swift = set(), set(), set()
    for command, status, said in results:
        if status == 0:
            continue
        if command.split()[0] == "tools/conform" and status == 1:
            probes.update("%s/%s" % match for match in PROBE_FAILED.findall(said))
        if CHECK_SUITES.fullmatch(command):
            for line in said.splitlines():
                if not (case := CHECKED_CASE.match(line)) or (command, case[1]) in listed:
                    continue
                if test := PYTHON_ID.fullmatch(case[1]):
                    python.add(test[2])
                elif test := SWIFT_NAME.fullmatch(case[1]):
                    swift.add("%s/%s" % test.groups())
    return probes, python, swift


def passed_tests(log, python, swift):
    """Those of the tests that the log of `tools/build --only` shows passing."""
    passing = {"%s/%s" % match for match in XCTEST_PASSED.findall(log)} & swift
    lines = log.split("\n")
    commands = [line for line in lines if line.startswith("$ ") and " %s --only " % PYTHON_RUNNER in line]
    if not commands:
        return passing
    ended = "tools/build: error: %s ended with status " % commands[-1][2:]
    status = next((line[len(ended):] for line in lines if line.startswith(ended)), "0")
    # A run that failed tells only of the tests it did not name when it names every failure.
    if status != "0" and not (status == "1" and any(PYTHON_COMPLETE.match(line) for line in lines)):
        return passing
    failed = {match[2] for line in lines if line.startswith(PYTHON_FAILED) and (match := PYTHON_ID.fullmatch(line[len(PYTHON_FAILED):]))}
    skipped = {name for name in python if any("(%s)" % name in line and " ... skipped " in line for line in lines)}
    return passing | (python - failed - skipped)


def still_named(lines, results, listed=frozenset()):
    """Those of the lines of report() that `results` still have a failure for."""
    named = set().union(*failures(results, listed))
    if not named:
        return []
    return [line for line in lines if not line.startswith(PREFIX) or line[len(PREFIX):] in named]


def report(wt, results, work=None, run=run, restore=None, listed=frozenset()):
    """The lines a failed check adds; none where nothing differs or no Work build can be made."""
    probes, python, swift = failures(results, listed)
    if not probes and not python and not swift:
        return []
    kind, _ = work if work is not None else build_kind.effective(wt, {build_kind.VARIABLE: build_kind.WORK})
    if kind != build_kind.WORK:
        return []
    passing, unjudged = [], []
    try:
        for area in sorted({probe.rsplit("/", 1)[0] for probe in probes}):
            status, said = run(wt, "tools/conform --filter %s --verbose --no-write" % area)
            if status not in (0, 1):
                unjudged.append("%s (tools/conform ended with status %d)" % (area, status))
                continue
            shown = {"%s/%s" % match for match in PROBE_PASSED.findall(said)}
            shown -= {"%s/%s" % match for match in PROBE_FAILED.findall(said)}
            passing += sorted(probes & shown)
        if python or swift:
            status, said = run(wt, "tools/build --test --only " + ",".join(sorted(python) + sorted(swift)))
            log = BUILD_LOG.search(said)
            if status not in (0, 1) or log is None:
                unjudged.append("the failed tests (tools/build ended with status %d)" % status)
            else:
                with open(os.path.join(wt, log[1]), errors="replace") as f:
                    passing += sorted(passed_tests(f.read(), python, swift))
    except (OSError, subprocess.TimeoutExpired) as error:
        unjudged.append("the run could not be made (%s)" % error)
    finally:
        # What follows the check finds the tree of the full build in place.
        (restore or (lambda: build_kind.switch(os.path.join(wt, ".build", "nashi-target"), build_kind.FULL)))()
    return [PREFIX + name for name in passing] + [UNJUDGED + reason for reason in unjudged]
