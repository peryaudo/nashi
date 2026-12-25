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
from hang_limit import HANG_LIMIT

COPIED = ("Makefile", "tools/build", "harness/env.sh", "harness/limited", "harness/checkout_env.py",
          "harness/check_details.py", "harness/target_modules.py", "harness/build_units.py", "harness/build_kind.py",
          "harness/first_build.py", "harness/relocation.py", "toolchain/SWIFT_VERSION",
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
        # What step 2 leaves, newer than everything it is made from.
        inventory = runpy.run_path(str(ROOT / "harness/target_modules.py"))
        for executable in inventory["TARGET_EXECUTABLES"]:
            cls.write(".build/nashi-target/bin/" + executable, "")
        # A record of every unit (harness/target-reuse.md): without one the unit is made again.
        for unit in ("frameworks", "QuartzCore", "UIKit", *inventory["TARGET_SWIFT_MODULES"], *inventory["TARGET_EXECUTABLES"]):
            cls.write(".build/nashi-target/records/%s.json" % unit,
                      json.dumps(dict(version=1, inputs="", read={}, outputs={}, interface="")))
        # None of them was kept, so they are up to date under the checks' NASHI_EVERY_UNIT too.
        cls.write(".build/nashi-target/all-made", "")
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

    def test_an_xctest_suite(self):
        said = self.only("Arithmetic", 0)
        self.assertIn("Executed 2 tests, with 0 failures", said)
        self.assertIn("testMultiplies", said)
        self.assertNotIn("testFails", said)
        self.assertIn("only Arithmetic: this is no whole run", said)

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


if __name__ == "__main__":
    unittest.main()
