# SPDX-License-Identifier: Apache-2.0
"""Runs the tests of a file in several processes at once.

A file whose tests mostly wait for the programs they start ends with `in_parts.main()` in place of
`unittest.main()`. Run without arguments it runs the tests the way
Tests/NashiBuildTests/run_tests.py runs the Python build tests: each in a process of its own, a
class or module with a fixture in one process for all its tests, as many processes at once as the
compilers may use. A process that did not pass prints its report, so a failure is reported under the
name it always had. One that has not ended after HANG_LIMIT seconds for each of its tests is killed
with what it started. The file run with the names of tests, or with any option, is unittest's.
"""
import concurrent.futures
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest
import uuid

sys.path.append(str(Path(__file__).resolve().parents[1]))
from hang_limit import HANG_LIMIT

PART = "--part"
RAN = re.compile(r"^Ran (\d+) tests? in ", re.M)
NO_TESTS = 5
# unittest's heading for a setUpClass or setUpModule that raised: its tests are not run.
FIXTURE_FAILED = re.compile(r"^ERROR: setUp(?:Class|Module) \([\w.]+\)$", re.M)
SKIPPED = re.compile(r"^(?:OK|FAILED) \(.*?\bskipped=(\d+)", re.M)


def tests_of(suite):
    for test in suite:
        if isinstance(test, unittest.TestSuite):
            yield from tests_of(test)
        else:
            yield test


def main(modules=("__main__",)):
    if sys.argv[1:2] == [PART]:
        unittest.main(module=None, argv=[sys.argv[0], *sys.argv[2:]])
    if len(sys.argv) > 1:
        unittest.main()
    tests = list(tests_of(unittest.defaultTestLoader.loadTestsFromNames(modules)))
    names = [test.id() for test in tests]
    # A module that cannot be loaded is a test that fails, and only whole: unittest names it by itself.
    if not names or any(name.startswith("unittest.loader.") for name in names):
        unittest.main(module=None, argv=[sys.argv[0], *modules])
    sys.exit(run(tests))


def command_of(share):
    args = [sys.executable, *subprocess._args_from_interpreter_flags()]
    # Only the active wrapper can opt this script's parts into its case channel.
    events = sys.modules.get("check_events")
    if events is not None and events.WRAPPED_SCRIPT == os.path.realpath(sys.argv[0]):
        args.append(events.__file__)
    return [*args, sys.argv[0], PART, *share]


def judge(share, status, said):
    """0 if every test of a process passed, 1 if tests or fixtures failed, 2 if it did not run all
    of them. A report that is complete accounts for the tests a fixture kept from running: by the
    fixture's error, or as a skip."""
    ran = RAN.findall(said)
    accounted = ran and (int(ran[-1]) == len(share)
                         or int(ran[-1]) < len(share) and (FIXTURE_FAILED.search(said) or SKIPPED.search(said)))
    # unittest ends with 5, not 1, when a fixture's error is all that its run has to show.
    if status == NO_TESTS and FIXTURE_FAILED.search(said):
        status = 1
    return status if status in (0, 1) and accounted else 2


def write(said):
    sys.stderr.write(said if said.endswith("\n") else said + "\n")


def run(tests):
    """0 if every test passed, 1 if tests failed, 2 if a process did not run all of its tests."""
    sys.path.append(str(Path(__file__).resolve().parents[2] / "Tests" / "NashiBuildTests"))
    import run_tests

    units = {}
    for test in tests:
        units.setdefault(run_tests.unit_of(test), []).append(test.id())

    def run_unit(share):
        token = uuid.uuid4().hex
        with tempfile.TemporaryFile() as output:
            process = subprocess.Popen(command_of(share), stdin=subprocess.DEVNULL, stdout=output,
                                       stderr=subprocess.STDOUT,
                                       env=dict(os.environ, **{run_tests.UNIT_MARK: token}))
            hung = False
            try:
                process.wait(HANG_LIMIT * len(share))
            except subprocess.TimeoutExpired:
                hung = True
            if process.returncode not in (0, 1):
                # Found before the parent links are gone.
                others = run_tests.started_by(process.pid, token)
                process.kill()
                process.wait()
                run_tests.kill_all(others)
            output.seek(0)
            return share, process.returncode, hung, output.read().decode("utf-8", "replace")

    count = run_tests.processes()
    result = skipped = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=count) as pool:
        for share, status, hung, said in pool.map(run_unit, units.values()):
            skipped += sum(map(int, SKIPPED.findall(said)[-1:]))
            judged = judge(share, status, said)
            if status == 0 and judged == 0:
                continue
            write(said)
            result = max(result, judged)
            if judged == 2:
                ran = RAN.findall(said)
                sys.stderr.write("in_parts: a part of %d tests ended with status %d after %s\n"
                                 % (len(share), status, ran[-1] if ran else "none of them"))
                sys.stderr.write("in_parts: that part held %s%s\n"
                                 % (", ".join(share), ", and was killed as hung" if hung else ""))
            sys.stderr.flush()
    sys.stderr.write("in_parts: %d tests in %d processes, %d at a time, %d skipped\n"
                     % (len(tests), len(units), count, skipped))
    sys.stderr.flush()
    return result
