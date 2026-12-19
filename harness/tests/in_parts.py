# SPDX-License-Identifier: Apache-2.0
"""Runs the tests of a file in several processes at once.

A file whose tests mostly wait for the programs they start ends with `in_parts.main()` in place of
`unittest.main()`. Run without arguments it shares its tests out among PARTS processes and prints
what each of them printed, so a failure is reported under the name it always had. The file run
with the names of tests, or with any option, is unittest's as before.
"""
import re
import subprocess
import sys
import tempfile
import unittest

PARTS = 6
PART = "--part"
RAN = re.compile(r"^Ran (\d+) tests? in ", re.M)


def names_of(suite):
    for test in suite:
        if isinstance(test, unittest.TestSuite):
            yield from names_of(test)
        else:
            yield test.id()


def main(modules=("__main__",), parts=PARTS):
    if sys.argv[1:2] == [PART]:
        unittest.main(module=None, argv=[sys.argv[0], *sys.argv[2:]])
    if len(sys.argv) > 1:
        unittest.main()
    names = list(names_of(unittest.defaultTestLoader.loadTestsFromNames(modules)))
    # A module that cannot be loaded is a test that fails, and only whole: unittest names it by itself.
    if not names or any(name.startswith("unittest.loader.") for name in names):
        unittest.main(module=None, argv=[sys.argv[0], *modules])
    sys.exit(run(names, parts))


def run(names, parts):
    """0 if every test passed, 1 if tests failed, 2 if a part did not run all of its tests."""
    shares = [share for share in (names[first::parts] for first in range(parts)) if share]
    started = []
    try:
        for share in shares:
            output = tempfile.TemporaryFile()
            started.append((share, output, subprocess.Popen(
                [sys.executable, *subprocess._args_from_interpreter_flags(), sys.argv[0], PART, *share],
                stdin=subprocess.DEVNULL, stdout=output, stderr=subprocess.STDOUT)))
        result = 0
        for share, output, process in started:
            status = process.wait()
            output.seek(0)
            said = output.read().decode("utf-8", "replace")
            sys.stderr.write(said if said.endswith("\n") else said + "\n")
            ran = RAN.findall(said)
            if status not in (0, 1) or not ran or int(ran[-1]) != len(share):
                sys.stderr.write("in_parts: a part of %d tests ended with status %d after %s\n"
                                 % (len(share), status, ran[-1] if ran else "none of them"))
                result = 2
            result = max(result, status) if status in (0, 1) else 2
        sys.stderr.write("in_parts: %d tests in %d parts\n" % (len(names), len(shares)))
        sys.stderr.flush()
        return result
    finally:
        for _, output, process in started:
            if process.poll() is None:
                process.terminate()
                process.wait()
            output.close()
