#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/tests/in_parts.py: what a file of tests prints and returns when it runs in parts."""
import os
import subprocess
import sys
import tempfile
import textwrap
import unittest

sys.path.append(os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
from hang_limit import HANG_LIMIT

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import check_details
import flaky_tests

COMMAND = "python3 harness/tests/test_dispatch.py"


class InPartsTest(unittest.TestCase):
    def run_file(self, body, *arguments, end="in_parts.main()"):
        home = tempfile.TemporaryDirectory()
        self.addCleanup(home.cleanup)
        path = os.path.join(home.name, "test_demo.py")
        with open(path, "w") as f:
            f.write("import os, sys, unittest\nsys.path.insert(0, %r)\nimport in_parts\nLOG = %r\n" % (HERE, os.path.join(home.name, "log"))
                    + "def ran(name):\n    with open(LOG, 'a') as f:\n        f.write(name + ' %d\\n' % os.getpid())\n"
                    + textwrap.dedent(body) + "\nif __name__ == '__main__':\n    " + end + "\n")
        done = subprocess.run([sys.executable, "-B", path, *arguments], capture_output=True, text=True, timeout=HANG_LIMIT)
        log = []
        if os.path.exists(os.path.join(home.name, "log")):
            with open(os.path.join(home.name, "log")) as f:
                log = [line.split() for line in f]
        return done, log

    TEN = """
        class Ten(unittest.TestCase):
            pass
        for k in range(10):
            setattr(Ten, "test_%d" % k, lambda self, k=k: (ran(str(k)), self.assertNotIn(k, FAILING)))
        """

    def test_every_test_runs_once_and_in_several_processes(self):
        done, log = self.run_file("FAILING = ()" + textwrap.dedent(self.TEN))
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertEqual(sorted(name for name, _ in log), [str(k) for k in range(10)])
        self.assertEqual(len({pid for _, pid in log}), 6)
        self.assertIn("in_parts: 10 tests in 6 parts\n", done.stderr)

    def test_failures_have_the_names_the_judge_reads_from_a_run_in_one_process(self):
        body = "FAILING = (2, 5, 8)" + textwrap.dedent(self.TEN)
        parts, _ = self.run_file(body)
        whole, _ = self.run_file(body, end="unittest.main()")
        self.assertEqual((parts.returncode, whole.returncode), (1, 1))
        named = [check_details.details(COMMAND, done.stderr.split("\n"), False) for done in (parts, whole)]
        self.assertEqual(len(named[0]), 3, parts.stderr)
        self.assertEqual(*named)
        listed = {(COMMAND, case, "harness/x") for case in named[0]}
        self.assertEqual(flaky_tests.quarantined(COMMAND, 1, parts.stderr, listed), named[0])

    def test_a_part_that_dies_is_an_error_and_not_a_named_failure(self):
        done, _ = self.run_file("""
            class Dies(unittest.TestCase):
                def test_dies(self): os._exit(0)
                def test_fails(self): self.fail()
            """)
        self.assertEqual(done.returncode, 2, done.stderr)
        self.assertIn("in_parts: a part of 1 tests ended with status 0 after none of them\n", done.stderr)

    def test_a_module_that_cannot_be_loaded_is_an_error(self):
        done, log = self.run_file("""
            class Fine(unittest.TestCase):
                def test_fine(self): ran("fine")
            """, end="in_parts.main(('__main__', 'test_not_there'))")
        self.assertEqual(done.returncode, 1, done.stderr)
        self.assertIn("test_not_there", done.stderr)

    def test_the_tests_of_every_module_named_run_and_can_fail(self):
        done, log = self.run_file("""
            with open(os.path.join(os.path.dirname(LOG), "test_second.py"), "w") as f:
                f.write("import unittest\\nclass Second(unittest.TestCase):\\n"
                        "    def test_second(self):\\n        self.fail()\\n    def test_third(self):\\n        pass\\n")
            class First(unittest.TestCase):
                def test_first(self): ran("first")
            """, end="in_parts.main(('__main__', 'test_second'))")
        self.assertEqual(done.returncode, 1, done.stderr)
        self.assertEqual([name for name, _ in log], ["first"])
        self.assertIn("FAIL: test_second (test_second.Second.test_second)\n", done.stderr)
        self.assertIn("in_parts: 3 tests in 3 parts\n", done.stderr)

    def test_named_tests_run_alone_in_the_one_process(self):
        done, log = self.run_file("FAILING = ()" + textwrap.dedent(self.TEN), "Ten.test_3", "Ten.test_4")
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertEqual([name for name, _ in log], ["3", "4"])
        self.assertEqual(len({pid for _, pid in log}), 1)


if __name__ == "__main__":
    unittest.main()
