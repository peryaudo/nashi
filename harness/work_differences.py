# SPDX-License-Identifier: Apache-2.0
"""What a failed check says of the kind of build (harness/build-kinds.md).

After a failure the failed public probes and Python tests run once more with the build of a Work
step. Those that pass there fail by the kind of build and are named; holdout probes, which no
Work step runs, never are.
"""
import os
import re
import subprocess

import build_kind

PROBE = re.compile(r"^FAIL ([A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*)/([A-Za-z0-9_]+)$", re.M)
TEST_FAILED = re.compile(r"^(?:FAIL|ERROR): \w+ \((test_\w+\.\w+\.\w+)\)", re.M)
TEST_PASSED = re.compile(r"^\w+ \((test_\w+\.\w+\.\w+)\).*\.\.\. ok$", re.M)
PREFIX = "make check: passes with the build of a Work step: "
RUN_SECONDS = 3600


def run(wt, command):
    """(status, output) of `command` under harness/limited with the Work kind."""
    env = dict(os.environ, **{build_kind.VARIABLE: build_kind.WORK})
    done = subprocess.run(["harness/limited", "bash", "-c", ". harness/env.sh && exec " + command], cwd=wt, env=env,
                          stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                          errors="replace", timeout=RUN_SECONDS)
    return done.returncode, done.stdout


def failures(results):
    """(public probes, Python tests) that the failed commands of a check name."""
    probes, tests = set(), set()
    for command, status, said in results:
        if status == 0:
            continue
        if command.split()[0] == "tools/conform" and status == 1:
            probes.update("%s/%s" % match for match in PROBE.findall(said))
        tests.update(TEST_FAILED.findall(said))
    return probes, tests


def report(wt, results, work=None, run=run, restore=None):
    """The lines a failed check adds; none where nothing differs or no Work build can be made."""
    probes, tests = failures(results)
    if not probes and not tests:
        return []
    kind, _ = work if work is not None else build_kind.effective(wt, {build_kind.VARIABLE: build_kind.WORK})
    if kind != build_kind.WORK:
        return []
    passing, unjudged = [], []
    try:
        for area in sorted({probe.rsplit("/", 1)[0] for probe in probes}):
            status, said = run(wt, "tools/conform --filter " + area)
            if status not in (0, 1):
                unjudged.append("%s (tools/conform ended with status %d)" % (area, status))
                continue
            still = {"%s/%s" % match for match in PROBE.findall(said)}
            passing += sorted(probe for probe in probes - still if probe.rsplit("/", 1)[0] == area)
        if tests:
            status, said = run(wt, "tools/build --test --only " + ",".join(sorted(tests)))
            if status not in (0, 1):
                unjudged.append("the failed tests (tools/build ended with status %d)" % status)
            else:
                passing += sorted(tests & set(TEST_PASSED.findall(said)))
    except (OSError, subprocess.TimeoutExpired) as error:
        unjudged.append("the run could not be made (%s)" % error)
    finally:
        # What follows the check finds the tree of the full build in place.
        (restore or (lambda: build_kind.switch(os.path.join(wt, ".build", "nashi-target"), build_kind.FULL)))()
    lines = [PREFIX + name for name in passing]
    lines += ["make check: not told apart by the kind of build: " + reason for reason in unjudged]
    return lines
