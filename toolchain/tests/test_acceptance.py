#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Acceptance test 5 of M2 (PROMPT.md §9.1) with Nashi's toolchain, run by `make check` through test_build.py.

The test piece is toolchain/acceptance/5-combine-piece: a minimal Combine of pure Swift
(MiniCombine.swift) and its tests (main.swift, 14 checks, one printed line each). The judge is
toolchain/acceptance/run, driven as a process against toolchain/acceptance/README.md. It gets
the compilers toolchain/build kept of its last job that ended with status 0, which these tests
take as test_stdlib.py does, in the layout the runner asks for (a directory whose `usr` is the
kept copy), and the triple of the target and nothing else: no search path, no library.

- The runner reports test 5 as `pass` for the target: unoptimized, optimized, and deploying to
  an earlier iOS version than the pinned one. The verdicts of tests 1-4 are not judged here:
  they need Nashi's Foundation and UIKit, which the units that own those modules hand over.
- The program the runner's command builds is one of the target: it needs the Objective-C
  runtime and the standard library of the target, the compiler and the linker say nothing
  while it is built, and it prints the expected file.
- The configuration is the one of tests 1-4 ("with the configuration above"): sources added to
  a copy of the piece that state `os(iOS)`, `canImport` of nothing but the standard library,
  and Objective-C interop print the target's answers with `--target` and other answers for the
  Linux host, so the triple given to the runner is what the piece is compiled for.
- The verdict is not empty: a copy of the piece with one behavior of MiniCombine.swift broken
  fails, and the program states the check of that behavior as failed; a changed expected file
  and a source that does not compile fail too. The runner's line for a failed check is how the
  program ended, with the number of failed checks: the program stops itself, and the lines it
  printed to a file are lost with it, so the tests read them from a terminal.

There is no compiler of the target unless a job of toolchain/build ended with status 0 on this
machine; every test here fails then and says so.
"""
import json
import os
import platform
import pty
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SUITE = os.path.join(ROOT, "toolchain", "acceptance")
RUN = os.path.join(SUITE, "run")
PIECE = "5-combine-piece"
SECONDS = 900
LINE = re.compile(r"([1-5]) ([a-z0-9-]+): (pass|not built|fail: \S.*)\Z")
CHECKS = 14

# Each: the name of a check of main.swift, text of MiniCombine.swift that occurs once, and what
# takes its place to break the behavior the check states.
BROKEN = (
    ("releasing the AnyCancellable cancels",
     "    deinit {\n        action?()\n    }\n",
     "    deinit {}\n"),
    ("values beyond the demand are dropped",
     "guard remaining > 0 else { return false }",
     "guard remaining >= 0 else { return false }"),
    ("a late subscriber gets the completion at once",
     "            conduit.finish(completion)\n            return\n",
     "            _ = completion\n            return\n"),
    ("demands add up, and stay unlimited",
     "return overflow ? .unlimited : Demand(limit: sum)",
     "return Demand(limit: overflow ? 0 : sum)"),
)

# What the target answers where the Linux host answers otherwise (toolchain/README.md, patches 0002, 0003 and 0005).
CONFIGURATION = '''
#if os(iOS)
print("os(iOS): true")
#else
print("os(iOS): false")
#endif
#if os(Linux)
print("os(Linux): true")
#else
print("os(Linux): false")
#endif
#if _runtime(_ObjC)
print("_runtime(_ObjC): true")
#else
print("_runtime(_ObjC): false")
#endif
#if targetEnvironment(simulator)
print("targetEnvironment(simulator): true")
#else
print("targetEnvironment(simulator): false")
#endif
'''
TARGET_ANSWERS = "os(iOS): true\nos(Linux): false\n_runtime(_ObjC): true\ntargetEnvironment(simulator): true\n"
HOST_ANSWERS = "os(iOS): false\nos(Linux): true\n_runtime(_ObjC): false\ntargetEnvironment(simulator): false\n"

sys.path.insert(0, HERE)
import test_objc4  # noqa: E402
import test_target  # noqa: E402


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def write(path, text):
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


class Case(unittest.TestCase):
    maxDiff = None

    @classmethod
    def setUpClass(cls):
        tool = test_target.load_tool()
        build = os.path.join(tool.toolchain_dir(), "build")
        with open(test_target.PINS) as f:
            (pin,) = [entry["commit"] for entry in json.load(f)["repositories"] if entry["name"] == "swift"]
        swiftc, problem = test_target.compiler_to_try(tool, build, pin, test_target.PATCHES)
        if problem is not None:
            raise AssertionError(problem)
        try:
            kept, cls.triple = tool.good_stdlib(build)
            tool.good_clang(build)
        except tool.Failed as error:
            raise AssertionError("%s; run toolchain/build and wait for its exit line with status 0 (toolchain/README.md)" % error)
        if kept != swiftc:
            raise AssertionError("the standard library is that of %s, and the compiler to try is %s" % (kept, swiftc))
        cls.arch = platform.machine()
        cls.home = os.path.join(os.path.dirname(os.path.dirname(swiftc)), "lib", "swift", tool.SUBDIR)
        cls.work = tempfile.mkdtemp(prefix="nashi-acceptance-5-test-")
        cls.addClassCleanup(shutil.rmtree, cls.work, True)
        # The layout toolchain/acceptance/run takes with --toolchain: <dir>/usr/bin/swiftc.
        cls.toolchain = os.path.join(cls.work, "toolchain")
        os.mkdir(cls.toolchain)
        os.symlink(os.path.dirname(os.path.dirname(swiftc)), os.path.join(cls.toolchain, "usr"))
        cls.swiftc = os.path.join(cls.toolchain, "usr", "bin", "swiftc")
        with open(os.path.join(SUITE, "tests.json"), encoding="utf-8") as f:
            cls.manifest = json.load(f)
        (cls.test,) = [test for test in cls.manifest["tests"] if test["id"] == 5]
        cls.expected = read(os.path.join(SUITE, cls.test["dir"], cls.test["expected"]))

    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="case-", dir=self.work)
        self.scratch = os.path.join(self.tmp, "scratch")  # the runner's TMPDIR: must be empty after every run
        os.mkdir(self.scratch)

    def runner(self, *args, triple=None):
        """(exit status, {id: verdict}, standard error) of the runner with the kept compilers, for the target or for `triple`."""
        environment = dict(os.environ, TMPDIR=self.scratch)
        result = subprocess.run([sys.executable, RUN, "--toolchain", self.toolchain, "--target", triple or self.triple, *args],
                                stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, env=environment)
        self.assertEqual(os.listdir(self.scratch), [], "the runner left files in its temporary directory")
        self.assertNotIn("Traceback", result.stderr)
        found = []
        for line in result.stdout.splitlines():
            match = LINE.match(line)
            self.assertIsNotNone(match, "not a line of the documented form: %r" % line)
            found.append((int(match.group(1)), match.group(2), match.group(3)))
        self.assertEqual([(number, name) for number, name, _ in found],
                         [(test["id"], test["name"]) for test in self.manifest["tests"]], result.stdout + result.stderr)
        return result.returncode, {number: verdict for number, _, verdict in found}, result.stderr

    def assert_passes(self, result):
        code, verdicts, err = result
        self.assertEqual(verdicts[5], "pass", err)
        self.assertNotIn("5 combine-piece", err)
        # Status 0 is all five; 1 is a failure among tests 1-4, which are not built with their modules here.
        self.assertEqual(code, 0 if all(verdict == "pass" for verdict in verdicts.values()) else 1, err)

    def assert_fails(self, result, *messages):
        """Test 5 failed, with each of `messages` on its line."""
        code, verdicts, err = result
        self.assertEqual(code, 1, err)
        self.assertTrue(verdicts[5].startswith("fail: "), verdicts)
        for message in messages:
            self.assertIn(message, verdicts[5])
        self.assertIn("5 combine-piece: " + verdicts[5][len("fail: "):][:40], err)

    def built(self, directory):
        """The program of test 5 from the sources in `directory`, built for the target by the one command README.md
        states for a test with only Swift sources ("Build steps"), which must say nothing."""
        work = tempfile.mkdtemp(prefix="build-", dir=self.tmp)
        program = os.path.join(work, "test")
        sources = [os.path.join(directory, name) for name in self.test["swift"]]
        done = subprocess.run([self.swiftc, "-target", self.triple, "-module-name", self.test["module"], *sources, "-o", program],
                              stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, cwd=work)
        self.assertEqual((done.returncode, done.stdout, done.stderr), (0, "", ""))
        return program

    def imported(self, directory):
        """The modules the sources of test 5 in `directory` import when compiled for the target, as the compiler lists them."""
        work = tempfile.mkdtemp(prefix="imports-", dir=self.tmp)
        listed = os.path.join(work, "modules")
        sources = [os.path.join(directory, name) for name in self.test["swift"]]
        done = subprocess.run([self.swiftc, "-frontend", "-emit-imported-modules", "-target", self.triple, "-module-name",
                               self.test["module"], *sources, "-o", listed],
                              stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS, cwd=work)
        self.assertEqual((done.returncode, done.stdout, done.stderr), (0, "", ""))
        return read(listed).splitlines()

    def ran(self, program):
        empty = tempfile.mkdtemp(prefix="empty-", dir=self.tmp)
        return subprocess.run([program], stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60, cwd=empty)

    def ran_on_a_terminal(self, program):
        """(exit status, standard output, standard error) of `program` with a terminal as its standard output, where
        every line is written when it is printed: a program that stops itself loses what a file or a pipe had not got yet."""
        empty = tempfile.mkdtemp(prefix="empty-", dir=self.tmp)
        ours, theirs = pty.openpty()
        try:
            process = subprocess.Popen([program], stdin=subprocess.DEVNULL, stdout=theirs, stderr=subprocess.PIPE, cwd=empty)
        finally:
            os.close(theirs)
        try:
            output = b""
            while True:
                try:
                    piece = os.read(ours, 65536)
                except OSError:  # the other end is closed: the program ended
                    break
                if not piece:
                    break
                output += piece
            _, error = process.communicate(timeout=60)
        finally:
            os.close(ours)
            process.kill()
            process.wait()
        return process.returncode, output.decode("utf-8").replace("\r\n", "\n"), error.decode("utf-8", errors="replace")

    def copy_of_the_suite(self):
        """A copy of the repository's suite in which a test may change test 5; (the suite, the directory of test 5)."""
        suite = tempfile.mkdtemp(prefix="suite-", dir=self.tmp)
        shutil.copyfile(os.path.join(SUITE, "tests.json"), os.path.join(suite, "tests.json"))
        for test in self.manifest["tests"]:
            os.mkdir(os.path.join(suite, test["dir"]))
            for name in test["swift"] + test.get("objc", []) + test.get("headers", []) + [test["expected"]]:
                shutil.copyfile(os.path.join(SUITE, test["dir"], name), os.path.join(suite, test["dir"], name))
        return suite, os.path.join(suite, self.test["dir"])


class ThePiece(Case):
    def test_test_5_is_the_combine_piece_and_imports_nothing(self):
        self.assertEqual((self.test["name"], self.test["dir"]), ("combine-piece", PIECE))
        self.assertEqual(sorted(self.test), ["dir", "expected", "id", "module", "name", "swift"])  # pure Swift: no Objective-C, no header
        self.assertEqual(self.imported(os.path.join(SUITE, PIECE)), [])

    def test_an_import_in_any_form_is_listed(self):
        # What the check above would miss if the compiler's list were short: modules of the toolchain, which need no search path.
        forms = {"import Glibc\n": ["Glibc"],
                 "public import Glibc\n": ["Glibc"],
                 "let one = 1; import Glibc\n": ["Glibc"],
                 "@_exported import _Concurrency\n": ["_Concurrency"],
                 "import struct Synchronization.Mutex\n": ["Synchronization"],
                 "#if os(iOS)\nimport Glibc\n#endif\n": ["Glibc"],
                 "import Foundation\n": ["Foundation"]}
        for name in self.test["swift"]:
            for text, modules in forms.items():
                with self.subTest(source=name, text=text):
                    _, directory = self.copy_of_the_suite()
                    with open(os.path.join(directory, name), "a", encoding="utf-8") as f:
                        f.write(text)
                    self.assertEqual(self.imported(directory), modules)

    def test_the_expected_file_states_every_check_as_passed(self):
        lines = self.expected.splitlines(keepends=True)
        self.assertEqual(len(lines), CHECKS + 1)
        for line in lines[:-1]:
            self.assertRegex(line, r"\Aok \S.*\n\Z")
        self.assertEqual(len(set(lines)), len(lines))
        self.assertEqual(lines[-1], "%d checks, 0 failed\n" % CHECKS)
        for name, _, _ in BROKEN:
            self.assertIn("ok %s\n" % name, lines)


class WithTheToolchain(Case):
    def test_test_5_passes_for_the_target(self):
        self.assert_passes(self.runner())

    def test_test_5_passes_optimized(self):
        self.assert_passes(self.runner("--swiftc-flag=-O"))

    def test_test_5_passes_for_an_earlier_ios_version(self):
        self.assert_passes(self.runner(triple="%s-nashi-linux17.0-gnu" % self.arch))

    def test_the_program_of_the_runners_command_is_one_of_the_target(self):
        # README.md, "Build steps": a test with only Swift sources is one command.
        program = self.built(os.path.join(SUITE, PIECE))
        clang, problem = test_objc4.pinned_clang()
        self.assertIsNone(problem, problem)
        dynamic = subprocess.run([os.path.join(os.path.dirname(clang), "llvm-readelf"), "-d", program], stdin=subprocess.DEVNULL,
                                 capture_output=True, text=True, timeout=SECONDS)
        self.assertEqual(dynamic.returncode, 0, dynamic.stderr)
        needed = re.findall(r"\(NEEDED\)\s+Shared library: \[(.+)\]", dynamic.stdout)
        paths = re.findall(r"\((?:RUNPATH|RPATH)\)\s+Library r(?:un)?path: \[(.+)\]", dynamic.stdout)
        self.assertIn("libswiftCore.so", needed)
        self.assertEqual([name for name in needed if name.startswith("libobjc.")], ["libobjc.so.A"], needed)
        self.assertEqual([os.path.realpath(path) for entry in paths for path in entry.split(":")], [os.path.realpath(self.home)])
        ran = self.ran(program)
        self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (0, self.expected, ""))

    def with_the_configuration(self, answers):
        suite, directory = self.copy_of_the_suite()
        with open(os.path.join(directory, "main.swift"), "a", encoding="utf-8") as f:
            f.write(CONFIGURATION)
        write(os.path.join(directory, "expected.txt"), self.expected + answers)
        return suite

    def test_the_piece_is_compiled_with_the_configuration_of_the_target(self):
        self.assert_passes(self.runner("--suite", self.with_the_configuration(TARGET_ANSWERS)))

    def test_the_configuration_follows_the_triple_given_to_the_runner(self):
        host = "%s-unknown-linux-gnu" % self.arch
        self.assert_passes(self.runner("--suite", self.with_the_configuration(HOST_ANSWERS), triple=host))
        self.assert_fails(self.runner("--suite", self.with_the_configuration(TARGET_ANSWERS), triple=host),
                          "differs from expected.txt at line %d" % (CHECKS + 2), "os(iOS): false")
        self.assert_fails(self.runner("--suite", self.with_the_configuration(HOST_ANSWERS)),
                          "differs from expected.txt at line %d" % (CHECKS + 2), "os(iOS): true")


class Teeth(Case):
    def test_the_copy_of_the_suite_passes_unchanged(self):
        suite, _ = self.copy_of_the_suite()
        self.assert_passes(self.runner("--suite", suite))

    def test_each_broken_behavior_fails_at_its_check(self):
        source = read(os.path.join(SUITE, PIECE, "MiniCombine.swift"))
        for name, text, replacement in BROKEN:
            with self.subTest(check=name):
                self.assertEqual(source.count(text), 1, text)
                suite, directory = self.copy_of_the_suite()
                write(os.path.join(directory, "MiniCombine.swift"), source.replace(text, replacement))
                # The runner's verdict: the program built, counted its failed checks and stopped itself.
                code, verdicts, err = self.runner("--suite", suite)
                self.assertEqual(code, 1, err)
                match = re.fullmatch(r"fail: the program was killed by SIG(?:TRAP|ILL): CombinePiece/main\.swift:[0-9]+: "
                                     r"Fatal error: ([1-9][0-9]*) checks failed", verdicts[5])
                self.assertIsNotNone(match, verdicts[5])
                # Which checks: the lines of the same program, built by the runner's command.
                status, output, error = self.ran_on_a_terminal(self.built(directory))
                self.assertLess(status, 0, output + error)
                lines = output.splitlines(keepends=True)
                failed = [line for line in lines if line.startswith("FAILED ")]
                self.assertIn("FAILED %s\n" % name, failed)
                self.assertEqual(len(failed), int(match.group(1)))
                self.assertEqual(lines[-1], "%d checks, %d failed\n" % (CHECKS, len(failed)))
                self.assertEqual([line.replace("FAILED ", "ok ", 1) if line in failed else line for line in lines[:-1]],
                                 self.expected.splitlines(keepends=True)[:-1])

    def test_another_expected_file_fails(self):
        suite, directory = self.copy_of_the_suite()
        lines = self.expected.splitlines(keepends=True)
        changes = {"a failed check": (lines[:-1] + ["%d checks, 1 failed\n" % CHECKS], CHECKS + 1),
                   "the first line removed": (lines[1:], 1),
                   "one line more": (lines + ["ok one check more\n"], CHECKS + 2)}
        for name, (changed, line) in changes.items():
            with self.subTest(changed=name):
                write(os.path.join(directory, "expected.txt"), "".join(changed))
                self.assert_fails(self.runner("--suite", suite), "differs from expected.txt at line %d:" % line)

    def test_a_source_that_does_not_compile_fails(self):
        suite, directory = self.copy_of_the_suite()
        with open(os.path.join(directory, "MiniCombine.swift"), "a", encoding="utf-8") as f:
            f.write("let notAnInteger: Int = \"text\"\n")
        self.assert_fails(self.runner("--suite", suite), "swiftc exited with status 1", "MiniCombine.swift", "error:")

    def test_a_piece_that_imports_foundation_does_not_build(self):
        suite, directory = self.copy_of_the_suite()
        path = os.path.join(directory, "MiniCombine.swift")
        write(path, read(path) + "import Foundation\n")
        self.assert_fails(self.runner("--suite", suite), "swiftc exited with status 1", "error: no such module 'Foundation'")


class Wiring(unittest.TestCase):
    def test_make_check_runs_the_file_that_loads_these_tests(self):
        for target in ("lint", "check"):
            with self.subTest(target=target):
                result = subprocess.run(["make", "--no-print-directory", "-n", target], cwd=ROOT, stdin=subprocess.DEVNULL,
                                        capture_output=True, text=True, timeout=120)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertIn("python3 toolchain/tests/test_build.py", result.stdout.splitlines())

    def test_test_build_loads_every_test_of_this_file(self):
        main = sys.modules["__main__"]
        if os.path.realpath(getattr(main, "__file__", "")) == os.path.join(os.path.realpath(HERE), "test_build.py"):
            test_build = main
        else:
            import test_build
        here = sys.modules[__name__]

        def names(suite, module):
            for test in suite:
                if isinstance(test, unittest.TestSuite):
                    yield from names(test, module)
                elif type(test).__module__ == module:
                    yield "%s.%s" % (type(test).__name__, test._testMethodName)

        loader = unittest.TestLoader()
        own = sorted(names(loader.loadTestsFromModule(here), __name__))
        self.assertIn("WithTheToolchain.test_test_5_passes_for_the_target", own)
        # test_build.py imports this file by its name, also when this file is the one that was run.
        self.assertEqual(sorted(names(test_build.load_tests(loader, unittest.TestSuite(), None), "test_acceptance")), own)


if __name__ == "__main__":
    unittest.main()
