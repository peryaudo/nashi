#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""`make test ONLY=<name>[,<name>...]` in a scratch worktree with a package and Python tests of its own.

The target modules of the scratch tree are stand-ins that are up to date. Its package has two test
targets, one of which does not compile, so that a run which builds more than the named suite's test
program fails.
"""
import json
import os
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "harness"))
import aac_library
import build_units
from hang_limit import HANG_LIMIT
import optional_libraries

COPIED = ("Makefile", "tools/build", "harness/env.sh", "harness/limited", "harness/checkout_env.py",
          "harness/aac_library.py", "harness/check_details.py", "harness/target_modules.py", "harness/build_units.py", "harness/build_kind.py",
          "harness/optional_libraries.py",
          "harness/first_build.py", "harness/relocation.py", "harness/hang_limit.py", "toolchain/SWIFT_VERSION",
          "Tests/NashiBuildTests/run_tests.py")

PACKAGE = """// swift-tools-version: 6.0
import PackageDescription

let package = Package(name: "Scratch", targets: [
    .testTarget(name: "ATests"),
    .testTarget(name: "BrokenTests"),
])
"""

SUITES = """import XCTest

final class Arithmetic: XCTestCase {
    func testAdds() { XCTAssertEqual(1 + 1, 2) }
    func testMultiplies() { XCTAssertEqual(2 * 3, 6) }
}

final class Failing: XCTestCase {
    func testFails() { XCTFail("the scratch case failed") }
}

final class Helper {}
"""

BROKEN = """import XCTest

final class Broken: XCTestCase {
    func testBroken() { let number: Int = "no number"; _ = number }
}
"""

PYTHON = """import unittest


class Sample(unittest.TestCase):
    def test_one(self):
        pass

    def test_two(self):
        pass

    def test_fails(self):
        self.fail("the scratch test failed")
"""


FRAMEWORKS = """def kept_swiftc():
    return None


if __name__ == "__main__":
    print(2)
"""


class OneTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-one-test-")
        cls.addClassCleanup(scratch.cleanup)
        cls.tree = Path(scratch.name).resolve()
        subprocess.run(["git", "init", "-q"], cwd=cls.tree, check=True, timeout=HANG_LIMIT)
        for name in COPIED:
            cls.write(name, (ROOT / name).read_text(encoding="utf-8"))
            shutil.copymode(ROOT / name, cls.tree / name)
        cls.write("Package.swift", PACKAGE)
        cls.write("Tests/ATests/Suites.swift", SUITES)
        cls.write("Tests/BrokenTests/Broken.swift", BROKEN)
        cls.write("Tests/NashiBuildTests/test_sample.py", PYTHON)
        for directory in ("Sources", "ThirdParty"):
            (cls.tree / directory).mkdir()
        cls.write("tools/build-harfbuzz", "")
        # What run_tests.py asks how many processes may run at once (tools/build loads it too).
        cls.write("Sources/ObjCRuntime/build-frameworks", FRAMEWORKS)
        # What step 2 leaves, newer than everything it is made from.
        inventory = runpy.run_path(str(ROOT / "harness/target_modules.py"))
        for executable in inventory["TARGET_EXECUTABLES"]:
            cls.write(".build/nashi-target/bin/" + executable, "")
        # A record of every unit (harness/target-reuse.md): without one the unit is made again.
        for unit in ("frameworks", "QuartzCore", "NashiPublicSuffixes", "UIKit", *inventory["TARGET_SWIFT_MODULES"], *inventory["TARGET_EXECUTABLES"]):
            cls.write(".build/nashi-target/records/%s.json" % unit,
                      json.dumps(dict(version=1, inputs="", read={}, outputs={}, interface="")))
        libraries = {name: optional_libraries.available(name, HANG_LIMIT) for name in optional_libraries.PACKAGES}
        cls.write(".build/nashi-target/frameworks/" + optional_libraries.RECORD,
                  optional_libraries.encode(libraries))
        # None of them was kept, so they are up to date under the checks' NASHI_EVERY_UNIT too.
        cls.write(".build/nashi-target/all-made", "")
        cls.write(".build/nashi-target/frameworks/aac-input", build_units.digest(aac_library.discover().key))
        cls.write(".build/nashi-target/flags.json", json.dumps(dict(
            version=1, triple="stand-in", swiftc="/bin/true", clang="/bin/true",
            swiftc_flags=[], clang_flags=[], link_flags=[])))

    @classmethod
    def write(cls, name, text):
        path = cls.tree / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def make(self, *arguments, environment=None):
        env = {name: value for name, value in os.environ.items()
               if name not in ("MAKEFLAGS", "MFLAGS", "MAKELEVEL", "MAKEOVERRIDES", "ONLY")}
        env.update(environment or {})
        return subprocess.run(["make", "--no-print-directory", *arguments], cwd=self.tree, env=env,
                              capture_output=True, text=True, timeout=HANG_LIMIT)

    def only(self, names, status):
        done = self.make("test", "ONLY=" + names)
        said = done.stdout + done.stderr
        # make ends with 2 for every failed recipe and names the recipe's own status.
        if status:
            self.assertEqual(done.returncode, 2, said)
            self.assertIn(f"Error {status}", done.stderr, said)
        else:
            self.assertEqual(done.returncode, 0, said)
        return said

    def test_one_test(self):
        said = self.only("test_sample.Sample.test_one", 0)
        self.assertIn("Ran 1 test in", said)
        self.assertIn("only test_sample.Sample.test_one: this is no whole run", said)
        self.assertNotIn("test_two", said)

    def test_two_tests(self):
        said = self.only("test_sample.Sample.test_one,test_sample.Sample.test_two", 0)
        self.assertIn("Ran 2 tests in", said)
        self.assertNotIn("test_fails", said)

    def test_the_whole_python_file_includes_the_failing_case(self):
        runner = "Tests/NashiBuildTests/run_tests.py"
        done = subprocess.run(["python3", "-B", runner, "--module", "test_sample"], cwd=self.tree,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 1, done.stdout + done.stderr)
        self.assertIn("Ran 3 tests in", done.stdout + done.stderr)
        self.assertIn("test_fails (test_sample.Sample.test_fails)", done.stderr)

    def test_an_xctest_suite(self):
        said = self.only("Arithmetic", 0)
        self.assertIn("Executed 2 tests, with 0 failures", said)
        self.assertIn("testMultiplies", said)
        self.assertNotIn("testFails", said)
        self.assertIn("only Arithmetic: this is no whole run", said)
        done = subprocess.run(["tools/build", "--suites-in", "Tests/ATests/Suites.swift"], cwd=self.tree,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertEqual(json.loads(done.stdout), ["Arithmetic", "Failing"])

    def test_one_xctest_case_beside_a_python_test(self):
        said = self.only("Arithmetic/testAdds,test_sample.Sample.test_two", 0)
        self.assertIn("Executed 1 test, with 0 failures", said)
        self.assertNotIn("testMultiplies", said)
        self.assertIn("Ran 1 test in", said)

    def test_a_failing_python_test(self):
        said = self.only("test_sample.Sample.test_fails,test_sample.Sample.test_one", 1)
        self.assertIn("AssertionError: the scratch test failed", said)
        self.assertIn("tools/build: tests failed", said)
        self.assertIn("this is no whole run", said)

    def test_a_failing_xctest_case(self):
        said = self.only("Failing/testFails", 1)
        self.assertIn("the scratch case failed", said)
        self.assertIn("tools/build: tests failed", said)

    def test_a_wrong_name_is_an_error_and_runs_nothing(self):
        for names, message in (
                ("test_sample.Sample.test_none", "no Python test has the name test_sample.Sample.test_none"),
                ("test_none.Sample.test_one", "no Python test has the name test_none.Sample.test_one"),
                ("Arithmetic,Nothing", "no XCTest suite has the name Nothing"),
                ("Arithmetic/testNone", "no XCTest test has the name Arithmetic/testNone"),
                ("Helper", "no XCTest test has the name Helper"),
                ("Arithmetic/testAdds/more", "is not a test name"),
                ("Arithmetic,", "'' is not a test name"),
                ("", "'' is not a test name")):
            with self.subTest(names=names):
                said = self.only(names, 2)
                self.assertIn(message, said)
                self.assertNotIn("Executed", said)
                self.assertNotIn("Ran ", said)

    def test_stale_target_modules_are_built_first(self):
        source = self.tree / "Sources/newer"
        source.write_text("", encoding="utf-8")
        flags = self.tree / ".build/nashi-target/flags.json"
        kept = flags.read_text(encoding="utf-8")
        self.addCleanup(flags.write_text, kept, encoding="utf-8")
        self.addCleanup(source.unlink)
        newer = flags.stat().st_mtime_ns + 1_000_000_000
        os.utime(source, ns=(newer, newer))
        said = self.only("test_sample.Sample.test_one", 3)
        self.assertIn("nothing builds Sources/newer for the Nashi target", said)
        self.assertNotIn("Ran ", said)

    def test_only_the_command_line_narrows_make_test(self):
        for arguments, environment, narrowed in ((("test",), None, False), (("test",), {"ONLY": "a"}, False),
                                                 (("test", "ONLY=a"), None, True)):
            with self.subTest(arguments=arguments, environment=environment):
                done = self.make("-n", *arguments, environment=environment)
                self.assertEqual(done.returncode, 0, done.stderr)
                self.assertIn("exec tools/build --test", done.stdout)
                self.assertEqual("--only" in done.stdout, narrowed, done.stdout)

# What a scratch test module starts with. `meet` returns only when both named tests are running.
HELPERS = """import atexit, os, subprocess, time, unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent


def mark(name, text=""):
    with open(HERE / name, "a") as f:
        f.write(text + "\\n")


def meet(mine, other):
    mark(mine)
    while not (HERE / other).exists():
        time.sleep(0.01)

"""

TOGETHER = HELPERS + """
class Together(unittest.TestCase):
    def test_left(self):
        print("left says one", flush=True)
        meet("left", "right")
        print("left says two", flush=True)
        mark("done-left")

    def test_right(self):
        print("right says one", flush=True)
        meet("right", "left")
        subprocess.run(["echo", "right says two"], check=True)
        mark("done-right")


class Shared(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        mark("set-up", str(os.getpid()))

    def test_first(self):
        mark("pids", str(os.getpid()))

    def test_second(self):
        mark("pids", str(os.getpid()))
"""

# test_audio.AudioDeviceTests is in APART.
APART_TEST = HELPERS + """
class AudioDeviceTests(unittest.TestCase):
    def test_runs_after_the_others(self):
        self.assertTrue((HERE / "done-left").exists() and (HERE / "done-right").exists())
"""

ALONE = HELPERS + """
class Alone(unittest.TestCase):
    def one(self):
        self.assertFalse((HERE / "inside").exists())
        mark("inside")
        time.sleep(0.5)
        (HERE / "inside").unlink()

    def test_a(self):
        self.one()

    def test_b(self):
        self.one()
"""

ENDING = HELPERS + """
class Dies(unittest.TestCase):
    def test_dies(self):
        print("before the end", flush=True)
        os._exit(7)

    def test_passes(self):
        pass


class Held(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        pass

    def test_1_passes(self):
        pass

    def test_2_dies(self):
        os._exit(7)

    def test_3_never_starts(self):
        pass


class AfterAll(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        atexit.register(os._exit, 3)

    def test_x(self):
        pass

    def test_y(self):
        pass


class Hangs(unittest.TestCase):
    def test_hangs(self):
        child = subprocess.Popen(["sleep", "600"], start_new_session=True)  # limit: stands for a child that hangs
        mark("child", str(child.pid))
        while True:
            time.sleep(0.1)
"""

SHORT_LIMIT = "HANG_LIMIT = 15  # limit: what the hanging scratch test provokes\n"


class Processes(unittest.TestCase):
    """run_tests.py in a scratch tree of its own, with a stand-in for the number of processes."""

    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-run-tests-")
        self.addCleanup(scratch.cleanup)
        self.tree = Path(scratch.name).resolve()
        for name in ("Tests/NashiBuildTests/run_tests.py", "harness/aac_library.py", "harness/check_details.py",
                     "harness/checkout_env.py", "harness/hang_limit.py"):
            self.write(name, (ROOT / name).read_text(encoding="utf-8"))
        self.count(2)

    def write(self, name, text):
        path = self.tree / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def module(self, name, text):
        self.write(f"Tests/NashiBuildTests/{name}.py", text)

    def count(self, number):
        self.write("Sources/ObjCRuntime/build-frameworks", f"print({number!r})\n")

    def read(self, name):
        return (self.tree / "Tests/NashiBuildTests" / name).read_text().split()

    def run_tests(self, *arguments):
        done = subprocess.run([sys.executable, "-B", "Tests/NashiBuildTests/run_tests.py", *arguments],
                              cwd=self.tree, capture_output=True, text=True, timeout=HANG_LIMIT)
        return done.returncode, done.stdout + done.stderr

    def named(self, said):
        return [line.removeprefix("nashi-python-tests: failed ").split()[0]
                for line in said.splitlines() if line.startswith("nashi-python-tests: failed ")]

    def test_tests_run_at_once_output_stands_together_and_a_class_shares_its_process(self):
        self.module("test_together", TOGETHER)
        self.module("test_audio", APART_TEST)
        status, said = self.run_tests()
        self.assertEqual(status, 0, said)
        self.assertIn("Ran 5 tests in", said)
        self.assertEqual(len(self.read("set-up")), 1)
        self.assertEqual(self.read("pids"), self.read("set-up") * 2)
        lines = said.splitlines()
        for side in ("left", "right"):
            start = next(i for i, line in enumerate(lines) if line.startswith(f"test_{side} ("))
            end = next(i for i in range(start, len(lines)) if lines[i].startswith("took "))
            block = "\n".join(lines[start:end + 1])
            self.assertIn(f"{side} says one", block)
            self.assertIn(f"{side} says two", block)
            self.assertNotIn("right says" if side == "left" else "left says", block)
            self.assertIn(f"test_{side}", lines[end])
        status, said = self.run_tests("--only", "test_together.Shared.test_second")
        self.assertEqual(status, 0, said)
        self.assertIn("Ran 1 test in", said)

    def test_no_more_processes_than_the_compilers_number(self):
        self.module("test_alone", ALONE)
        self.count(1)
        status, said = self.run_tests()
        self.assertEqual(status, 0, said)
        self.assertIn("1 at a time", said)
        for wrong in (0, "many"):
            self.count(wrong)
            status, said = self.run_tests()
            self.assertEqual(status, 2, said)
            self.assertIn("not a number of processes", said)
            self.assertNotIn("Ran ", said)

    def test_a_process_that_dies_or_hangs_fails_the_tests_it_held_and_no_others(self):
        self.module("test_ending", ENDING)
        self.write("harness/hang_limit.py", SHORT_LIMIT)
        status, said = self.run_tests()
        self.assertEqual(status, 1, said)
        self.assertEqual(self.named(said), ["test_2_dies", "test_3_never_starts", "test_dies", "test_hangs",
                                            "test_x", "test_y"], said)
        self.assertIn("nashi-python-tests: complete: 6 failed, each named", said)
        self.assertIn("Ran 8 tests in", said)
        self.assertIn("before the end", said)
        self.assertIn("ended with status 7 without its results", said)
        self.assertIn("ended with status 3", said)
        self.assertIn("reported nothing for 15 s and was killed", said)
        for pid in self.read("child"):
            try:
                state = Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()[0]
            except FileNotFoundError:
                continue
            self.assertEqual(state, "Z", "the hung test's child is still running")

    def test_failures_no_test_has_and_entries_of_apart_that_name_none(self):
        self.module("test_setup", HELPERS + "class C(unittest.TestCase):\n    @classmethod\n    def setUpClass(cls):\n"
                    "        raise OSError('no setup')\n\n    def test_a(self):\n        pass\n")
        status, said = self.run_tests()
        self.assertEqual((status, self.named(said)), (2, []), said)
        self.assertIn("no setup", said)
        self.module("test_setup", "raise ImportError('no such module here')\n")
        status, said = self.run_tests()
        self.assertEqual((status, self.named(said)), (2, []), said)
        self.assertIn("no such module here", said)
        self.module("test_setup", "")
        status, said = self.run_tests()
        self.assertEqual(status, 2, said)
        self.assertIn("Ran 0 tests in", said)
        self.module("test_audio", HELPERS + "class Other(unittest.TestCase):\n    def test_a(self):\n        pass\n")
        status, said = self.run_tests()
        self.assertEqual(status, 2, said)
        self.assertIn("APART names no test as test_audio.AudioDeviceTests", said)


if __name__ == "__main__":
    unittest.main()
