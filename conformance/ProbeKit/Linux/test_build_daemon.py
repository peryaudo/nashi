# SPDX-License-Identifier: Apache-2.0
"""Runs the tests of the build daemon, whose builds the runner asks for (harness/build-daemon
--self-test): what the second step of a build refuses before it builds, and what the daemon's
answer says when either step fails. Run by `tools/conform --selftest`, and so by `make check`.
None of them starts a compiler: the daemon's tests that build with Nashi's compilers are run by
the daemon itself, after the first good build of its life (the docstring of harness/build-daemon).
"""
import os
import re
import subprocess
import sys
import unittest

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
DAEMON = os.path.join(REPO, "harness", "build-daemon")
# The fewest tests a run of the daemon's own tests holds; a run of fewer has lost some.
TESTS = 27
REFUSED = "harness/build-daemon: the tests that build are run by the build daemon alone, after its first good build (harness/build-request)\n"


class BuildDaemon(unittest.TestCase):
    def test_the_tests_of_the_build_daemon_pass(self):
        done = subprocess.run([sys.executable, "-B", DAEMON, "--self-test"], cwd=REPO, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, text=True, errors="replace", timeout=3600)
        self.assertEqual(done.returncode, 0, done.stdout[-8000:])
        ran = re.search(r"^Ran (\d+) tests? in ", done.stdout, re.MULTILINE)
        self.assertIsNotNone(ran, done.stdout[-8000:])
        self.assertGreaterEqual(int(ran.group(1)), TESTS, done.stdout[-8000:])
        self.assertRegex(done.stdout, r"(?m)^OK$")

    def test_the_tests_that_build_are_not_run_for_whoever_types_them(self):
        done = subprocess.run([sys.executable, "-B", DAEMON, "--self-test-builds"], cwd=REPO, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60)
        self.assertEqual((done.returncode, done.stdout, done.stderr), (2, "", REFUSED))

    def test_the_daemon_takes_no_other_argument(self):
        done = subprocess.run([sys.executable, "-B", DAEMON, "--self-test", "--quick"], cwd=REPO, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60)
        self.assertEqual((done.returncode, done.stdout, done.stderr), (2, "", "usage: harness/build-daemon [--self-test]\n"))


if __name__ == "__main__":
    unittest.main()
