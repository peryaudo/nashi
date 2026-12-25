#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Run the Python tests of this directory and name the ones that failed.

    run_tests.py                     every test
    run_tests.py --only <id>...      these tests (module.Class.method); one that does not exist is not run
    run_tests.py --missing <id>...   runs nothing; prints each id that no test has. An id of a module
                                     that does not load is not printed: --only runs it and fails.

Exit status 0: every test that ran passed. 1: each failure is a test, named on the lines that
harness/check-signature.md, "Python tests of testSwiftPMBuildCommand", describes. 2: any other
failure, such as a module that cannot be imported or a full run of no test.
"""
import os
from pathlib import Path
import sys
import unittest

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.append(str(HERE.parents[1] / "harness"))
from check_details import PYTHON_FAILED, PYTHON_ID
from checkout_env import tests_env


def cases(suite):
    for item in suite:
        if isinstance(item, unittest.TestSuite):
            yield from cases(item)
        else:
            yield item


def name_of(test):
    """The id of a test method, or None for what stands in for a module or a class."""
    test = getattr(test, "test_case", test)  # a subtest counts as its method
    if not isinstance(test, unittest.TestCase) or type(test).__module__ == "unittest.loader":
        return None
    name = f"{test.id().rsplit('.', 1)[-1]} ({test.id()})"
    return name if PYTHON_ID.fullmatch(name) else None


def missing(wanted, found):
    ids = {test.id() for test in found}
    unloaded = {test.id().rsplit(".", 1)[-1] for test in found if name_of(test) is None}
    return [test_id for test_id in wanted if test_id not in ids and test_id.split(".")[0] not in unloaded]


def main(argv):
    if argv[:1] not in ([], ["--only"], ["--missing"]) or argv in (["--only"], ["--missing"]):
        sys.stderr.write("run_tests: usage: run_tests.py [--only|--missing <module.Class.method>...]\n")
        return 2
    wanted = set(argv[1:])
    os.environ.update(tests_env(HERE.parents[1]))
    suite = unittest.defaultTestLoader.discover(str(HERE))
    if argv[:1] == ["--missing"]:
        sys.stdout.write("".join(test_id + "\n" for test_id in missing(argv[1:], list(cases(suite)))))
        return 0
    if wanted:
        found = list(cases(suite))
        modules = {test_id.split(".")[0] for test_id in wanted}
        # A requested module that did not load stays in the run, to fail it.
        suite = unittest.TestSuite(test for test in found if test.id() in wanted
                                   or name_of(test) is None and test.id().rsplit(".", 1)[-1] in modules)
    result = unittest.TextTestRunner(verbosity=2, warnings="default").run(suite)
    failed = [test for test, _ in result.failures + result.errors] + result.unexpectedSuccesses
    names = [name_of(test) for test in failed]
    if not failed:
        # Only a replay may find that none of its tests exists.
        return 0 if result.wasSuccessful() and (result.testsRun or wanted) else 2
    if None in names:
        return 2
    names = sorted(set(names))
    sys.stderr.write("".join(f"{PYTHON_FAILED}{name}\n" for name in names)
                     + f"nashi-python-tests: complete: {len(names)} failed, each named\n")
    sys.stderr.flush()
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
