#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/tests/in_parts.py: what a file of tests prints and returns when it runs in parts."""
import os
import subprocess
import sys
import tempfile
import textwrap
import unittest
from unittest.mock import patch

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
        self.assertEqual(len({pid for _, pid in log}), 10)
        self.assertRegex(done.stderr, r"\Ain_parts: 10 tests in 10 processes, [1-9]\d* at a time, 0 skipped\n\Z")

    def test_a_module_that_cannot_be_loaded_is_an_error(self):
        done, log = self.run_file("""
            class Fine(unittest.TestCase):
                def test_fine(self): ran("fine")
            """, end="in_parts.main(('__main__', 'test_not_there'))")
        self.assertEqual(done.returncode, 1, done.stderr)
        self.assertIn("test_not_there", done.stderr)

    def test_the_tests_of_every_module_named_run_and_can_fail(self):
        done, log = self.run_file("""
            # Every test process runs this while others import the module: it appears as a whole.
            second = os.path.join(os.path.dirname(LOG), "test_second.py")
            with open(second + str(os.getpid()), "w") as f:
                f.write("import unittest\\nclass Second(unittest.TestCase):\\n"
                        "    def test_second(self):\\n        self.fail()\\n    def test_third(self):\\n        pass\\n")
            os.replace(f.name, second)
            class First(unittest.TestCase):
                def test_first(self): ran("first")
            """, end="in_parts.main(('__main__', 'test_second'))")
        self.assertEqual(done.returncode, 1, done.stderr)
        self.assertEqual([name for name, _ in log], ["first"])
        self.assertIn("FAIL: test_second (test_second.Second.test_second)\n", done.stderr)
        self.assertIn("in_parts: 3 tests in 3 processes, ", done.stderr)

    def test_named_tests_run_alone_in_the_one_process(self):
        done, log = self.run_file("FAILING = ()" + textwrap.dedent(self.TEN), "Ten.test_3", "Ten.test_4")
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertEqual([name for name, _ in log], ["3", "4"])
        self.assertEqual(len({pid for _, pid in log}), 1)

    def test_each_test_has_a_process_of_its_own_and_a_fixture_keeps_a_class_in_one(self):
        done, log = self.run_file("""
            class Alone(unittest.TestCase):
                def test_a(self): ran("a")
                def test_b(self): ran("b")
                @unittest.skip("not here")
                def test_skipped(self): pass
            class Shared(unittest.TestCase):
                @classmethod
                def setUpClass(cls): ran("setup")
                def test_c(self): ran("c")
                def test_d(self): ran("d")
            """)
        self.assertEqual(done.returncode, 0, done.stderr)
        pids = dict(log)
        self.assertEqual(sorted(name for name, _ in log), ["a", "b", "c", "d", "setup"])
        self.assertEqual(len({pids["a"], pids["b"], pids["c"]}), 3)
        self.assertEqual({pids["setup"], pids["c"]}, {pids["d"]})
        self.assertRegex(done.stderr, r"\Ain_parts: 5 tests in 4 processes, [1-9]\d* at a time, 1 skipped\n\Z")

    def test_runs_as_many_processes_at_once_as_the_compilers_may_use(self):
        body = """
            import time
            from hang_limit import HANG_LIMIT
            class Meet(unittest.TestCase):
                def meet(self, mine, other):
                    ran(mine)
                    end = time.monotonic() + HANG_LIMIT
                    while not os.path.exists(LOG) or other not in open(LOG).read():
                        self.assertLess(time.monotonic(), end, "the other test did not start")
                        time.sleep(0.01)
                def test_a(self): self.meet("first", "second")
                def test_b(self): self.meet("second", "first")
            """
        with patch.dict(os.environ, NASHI_COMPILER_THREADS="2"):
            done, _ = self.run_file(body)
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertIn("in_parts: 2 tests in 2 processes, %s at a time, 0 skipped\n"
                      % min(2, len(os.sched_getaffinity(0))), done.stderr)

    def test_failures_have_the_names_the_judge_reads_from_a_run_in_one_process(self):
        body = "FAILING = (2, 5, 8)" + textwrap.dedent(self.TEN)
        each, log = self.run_file(body)
        whole, _ = self.run_file(body, end="unittest.main()")
        self.assertEqual((each.returncode, whole.returncode), (1, 1))
        self.assertEqual(sorted(name for name, _ in log), [str(k) for k in range(10)])
        named = [check_details.details(COMMAND, done.stderr.split("\n"), False) for done in (each, whole)]
        self.assertEqual(len(named[0]), 3, each.stderr)
        self.assertEqual(*named)
        listed = {(COMMAND, case, "harness/x") for case in named[0]}
        self.assertEqual(flaky_tests.quarantined(COMMAND, 1, each.stderr, listed), named[0])
        self.assertEqual(each.stderr.count("\nRan 1 test in "), 3, each.stderr)

    def test_a_part_that_dies_is_an_error_and_not_a_named_failure(self):
        done, _ = self.run_file("""
            class Dies(unittest.TestCase):
                def test_dies(self): os._exit(0)
                def test_fails(self): self.fail()
            """)
        self.assertEqual(done.returncode, 2, done.stderr)
        self.assertIn("FAIL: test_fails (__main__.Dies.test_fails)\n", done.stderr)
        self.assertIn("in_parts: a part of 1 tests ended with status 0 after none of them\n"
                      "in_parts: that part held __main__.Dies.test_dies\n", done.stderr)

    def as_unittest(self, body):
        """The runs of one file by in_parts and by unittest, and what the judge reads of each."""
        each, log = self.run_file(body)
        whole, _ = self.run_file(body, end="unittest.main()")
        named = [check_details.details(COMMAND, done.stderr.split("\n"), False) for done in (each, whole)]
        # A file whose fixtures leave no test to run is status 5 to unittest; a failure among them is 1 here.
        expected = whole.returncode if whole.returncode != 5 else 1 if named[1] else 0
        self.assertEqual(each.returncode, expected, each.stderr)
        self.assertEqual(*named)
        self.assertNotIn("in_parts: a part of", each.stderr)
        return each, sorted(name for name, _ in log), named[0]

    def test_a_fixture_that_fails_is_a_named_failure_with_status_1(self):
        for fixture, name, tests in (
                ("""
                 class Broken(unittest.TestCase):
                     @classmethod
                     def setUpClass(cls): raise ValueError("no build")
                     def test_a(self): ran("a")
                     def test_b(self): ran("b")
                 """, "setUpClass (__main__.Broken)", []),
                ("""
                 def setUpModule(): raise ValueError("no build")
                 class Broken(unittest.TestCase):
                     def test_a(self): ran("a")
                 """, "setUpModule (__main__)", []),
                ("""
                 def setUpModule(): pass
                 class Broken(unittest.TestCase):
                     @classmethod
                     def setUpClass(cls): raise ValueError("no build")
                     def test_a(self): ran("a")
                 class Fine(unittest.TestCase):
                     def test_b(self): ran("b")
                 """, "setUpClass (__main__.Broken)", ["b"])):
            with self.subTest(name=name, tests=tests):
                each, log, named = self.as_unittest(textwrap.dedent(fixture))
                self.assertEqual((each.returncode, named, log), (1, {name}, tests), each.stderr)
                listed = {(COMMAND, name, "harness/x")}
                self.assertEqual(flaky_tests.quarantined(COMMAND, 1, each.stderr, listed), {name})

    def test_a_class_or_module_skipped_by_its_fixture_passes(self):
        for fixture, tests in (
                ("""
                 class Absent(unittest.TestCase):
                     @classmethod
                     def setUpClass(cls): raise unittest.SkipTest("not here")
                     def test_a(self): ran("a")
                     def test_b(self): ran("b")
                 """, []),
                ("""
                 def setUpModule(): raise unittest.SkipTest("not here")
                 class Absent(unittest.TestCase):
                     def test_a(self): ran("a")
                 """, []),
                ("""
                 def setUpModule(): pass
                 class Absent(unittest.TestCase):
                     @classmethod
                     def setUpClass(cls): raise unittest.SkipTest("not here")
                     def test_a(self): ran("a")
                 class Fine(unittest.TestCase):
                     def test_b(self): ran("b")
                 """, ["b"])):
            with self.subTest(fixture=fixture):
                each, log, named = self.as_unittest(textwrap.dedent(fixture))
                self.assertEqual((each.returncode, named, log), (0, set(), tests), each.stderr)
                self.assertRegex(each.stderr, r"at a time, 1 skipped\n\Z")

    def test_a_fixture_that_ends_its_process_is_an_error(self):
        done, _ = self.run_file("""
            class Dies(unittest.TestCase):
                @classmethod
                def setUpClass(cls): os._exit(1)
                def test_a(self): pass
            """)
        self.assertEqual(done.returncode, 2, done.stderr)
        self.assertIn("in_parts: that part held __main__.Dies.test_a\n", done.stderr)

    def test_a_hung_process_is_killed_with_what_it_started(self):
        done, log = self.run_file("""
            import signal, subprocess
            import held_at_sign
            held_at_sign.hold_waits(LOG)  # The hung test is timed once it has started its child.
            in_parts.HANG_LIMIT = 3  # limit: the hang is what the test provokes
            class Hangs(unittest.TestCase):
                def test_hangs(self):
                    child = subprocess.Popen(["sleep", "600"], start_new_session=True)  # limit: stands for what a hung test started
                    with open(LOG, "a") as f:
                        f.write("child %d\\n" % child.pid)
                    signal.pause()
            """)
        self.assertTrue(log, "no sign: the hung test started no child: " + done.stderr)
        self.assertEqual(done.returncode, 2, done.stderr)
        self.assertIn("in_parts: that part held __main__.Hangs.test_hangs, and was killed as hung\n", done.stderr)
        (_, child), = log
        try:
            with open("/proc/%s/stat" % child) as f:
                self.assertEqual(f.read().rsplit(")", 1)[1].split()[0], "Z")
        except FileNotFoundError:
            pass


if __name__ == "__main__":
    unittest.main()
