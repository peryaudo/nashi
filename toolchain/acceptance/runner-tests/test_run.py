#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of toolchain/acceptance/run. `make check` runs them: the `lint` target of the Makefile has a line for this file.

Except in OfficialToolchain no compiler runs. The toolchain is a stand-in: a directory whose
usr/bin/swiftc and usr/bin/clang are the script STAND_IN below. It records every command line it
gets, checks that the files it is given exist, and "builds" by copying the program the test
prepared for the module, so each test decides what the built program prints and how it ends. The
runner is always driven as a process, through its command line, against README.md beside it.

OfficialToolchain gives the runner the pinned official Swift toolchain (toolchain/SWIFT_VERSION,
where harness/env.sh looks for it) and judges test 5 alone, which imports nothing: its
expected.txt is what a real build of its sources prints. The verdicts of tests 1-4 with that
toolchain are not judged here; their expected files are predictions until Nashi's toolchain exists.
"""
import json
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import time
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SUITE = os.path.dirname(HERE)
RUN = os.path.join(SUITE, "run")
LINE = re.compile(r"([1-5]) ([a-z0-9-]+): (pass|not built|fail: \S.*)\Z")

STAND_IN = r'''#!/usr/bin/env python3
import json, os, shutil, sys
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
tool = os.path.basename(sys.argv[0])
args = sys.argv[1:]
with open(os.path.join(root, "log.jsonl"), "a") as log:
    log.write(json.dumps({"tool": tool, "args": args, "cwd": os.getcwd()}) + "\n")

def value(flag):
    return args[args.index(flag) + 1] if flag in args else None

def die(message):
    sys.stderr.write("stand-in %s: note: about to fail\n<unknown>:0: error: %s\n" % (tool, message))
    sys.exit(1)

for arg in args:
    if arg.endswith((".swift", ".m", ".h", ".o")) and arg != value("-o") and arg != value("-emit-objc-header-path"):
        if not os.path.isfile(arg):
            die("no such file: " + arg)
out = value("-o")
if out is None:
    die("no -o")
if tool == "clang":
    if "-c" not in args:
        die("clang is only asked to compile")
    includes = [args[i + 1] for i, a in enumerate(args) if a == "-I"]
    if not any(name.endswith("-Swift.h") for d in includes for name in os.listdir(d)):
        die("the generated Swift header is not on the include path")
    open(out, "w").write("objc-object")
    sys.exit(0)
module = value("-module-name")
if "-c" in args:
    broken = os.path.join(root, "compile-error", module)
    if os.path.exists(broken):
        sys.stderr.write(open(broken).read())
        sys.exit(1)
    open(out, "w").write("swift-object " + module)
    if value("-emit-objc-header-path"):
        open(value("-emit-objc-header-path"), "w").write("// generated")
    sys.exit(0)
objects = [a for a in args if a.endswith(".o")]
if objects:
    if module is not None:
        die("a link step names no module")
    module = open(objects[0]).read().split()[1]
    if [open(o).read() for o in objects[1:]] != ["objc-object"] * (len(objects) - 1) or len(objects) < 2:
        die("the link step lacks the Objective-C objects")
broken = os.path.join(root, "compile-error", module)
if os.path.exists(broken):
    sys.stderr.buffer.write(open(broken, "rb").read())
    sys.exit(1)
program = os.path.join(root, "programs", module)
if os.path.exists(program):
    shutil.copyfile(program, out)
    os.chmod(out, int(open(os.path.join(root, "mode")).read(), 8) if os.path.exists(os.path.join(root, "mode")) else 0o755)
sys.exit(0)
'''

FIXTURE_FILES = {
    1: {"main.swift": "// one\n", "expected.txt": "one\n"},
    2: {"main.swift": "// two\n", "Other.swift": "// two\n", "Thing.m": "// two\n", "Thing.h": "// two\n",
        "Bridge.h": "// two\n", "expected.txt": "two\nlines\n"},
    3: {"main.swift": "// three\n", "expected.txt": "three 梨\n"},
    4: {"main.swift": "// four\n", "A.swift": "// four\n", "expected.txt": "four\n"},
    5: {"main.swift": "// five\n", "expected.txt": "five\n"},
}


def fixture_manifest():
    return {"version": 1, "tests": [
        {"id": 1, "name": "one", "dir": "t1", "module": "M1", "swift": ["main.swift"], "expected": "expected.txt"},
        {"id": 2, "name": "two", "dir": "t2", "module": "M2", "swift": ["main.swift", "Other.swift"], "objc": ["Thing.m"],
         "headers": ["Thing.h", "Bridge.h"], "bridging_header": "Bridge.h", "expected": "expected.txt"},
        {"id": 3, "name": "three", "dir": "t3", "module": "M3", "swift": ["main.swift"], "expected": "expected.txt"},
        {"id": 4, "name": "four", "dir": "t4", "module": "M4", "swift": ["main.swift", "A.swift"], "expected": "expected.txt"},
        {"id": 5, "name": "five", "dir": "t5", "module": "M5", "swift": ["main.swift"], "expected": "expected.txt"},
    ]}


def printing(text):
    """A program that prints exactly `text` and exits with status 0."""
    return "#!/bin/sh\ncat <<'END_OF_OUTPUT'\n%sEND_OF_OUTPUT\n" % text


class RunnerCase(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="nashi-acceptance-test-")
        self.addCleanup(shutil.rmtree, self.tmp)
        self.scratch = os.path.join(self.tmp, "scratch")  # the runner's TMPDIR: must be empty after every run
        os.mkdir(self.scratch)
        self.suite = os.path.join(self.tmp, "suite")
        self.toolchain = os.path.join(self.tmp, "toolchain")

    # -- fixtures

    def make_suite(self, manifest=None):
        os.mkdir(self.suite)
        for number, files in FIXTURE_FILES.items():
            os.mkdir(os.path.join(self.suite, "t%d" % number))
            for name, text in files.items():
                self.write(os.path.join(self.suite, "t%d" % number, name), text)
        self.write_manifest(fixture_manifest() if manifest is None else manifest)

    def write_manifest(self, manifest):
        self.write(os.path.join(self.suite, "tests.json"), manifest if isinstance(manifest, str) else json.dumps(manifest))

    def write(self, path, text, mode=None):
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
        if mode is not None:
            os.chmod(path, mode)

    def make_toolchain(self, programs=None, tools=("swiftc", "clang")):
        """A stand-in toolchain whose built program for module M<n> prints the fixture's expected output, unless `programs` says otherwise."""
        os.makedirs(os.path.join(self.toolchain, "usr", "bin"))
        os.mkdir(os.path.join(self.toolchain, "programs"))
        os.mkdir(os.path.join(self.toolchain, "compile-error"))
        for tool in tools:
            self.write(os.path.join(self.toolchain, "usr", "bin", tool), STAND_IN, 0o755)
        chosen = {"M%d" % number: printing(files["expected.txt"]) for number, files in FIXTURE_FILES.items()}
        chosen.update(programs or {})
        for module, program in chosen.items():
            if program is not None:
                self.write(os.path.join(self.toolchain, "programs", module), program)

    def run_runner(self, *args, env=None, timeout=120, encoding="utf-8"):
        environment = dict(os.environ, TMPDIR=self.scratch)
        environment.pop("NASHI_TOOLCHAIN_DIR", None)
        environment.update(env or {})
        result = subprocess.run([sys.executable, RUN] + list(args), stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                stderr=subprocess.PIPE, env=environment, timeout=timeout)
        self.assertEqual(os.listdir(self.scratch), [], "the runner left files in its temporary directory")
        out = result.stdout.decode(encoding)
        self.assertTrue(out == "" or out.endswith("\n"), out)
        return result.returncode, out.splitlines(), result.stderr.decode(encoding, errors="replace")

    def run_fixture(self, *args, **kwargs):
        return self.run_runner("--suite", self.suite, "--toolchain", self.toolchain, *args, **kwargs)

    def log(self):
        with open(os.path.join(self.toolchain, "log.jsonl"), encoding="utf-8") as f:
            return [json.loads(line) for line in f]

    def verdicts(self, lines):
        """{id: verdict} of the five lines, which must be one per test, in order, in the documented form."""
        found = []
        for line in lines:
            match = LINE.match(line)
            self.assertIsNotNone(match, "not a line of the documented form: %r" % line)
            found.append((int(match.group(1)), match.group(3)))
        self.assertEqual([number for number, _ in found], [1, 2, 3, 4, 5], lines)
        return dict(found)

    def assert_no_verdict(self, result, message):
        code, lines, err = result
        self.assertEqual(code, 2, (lines, err))
        self.assertEqual(lines, [])
        self.assertIn(message, err)
        self.assertNotIn("Traceback", err)

    def assert_only_failure(self, result, number, message, others="pass"):
        """Test `number` failed with `message` on its line, the four others have the verdict `others`, exit status 1."""
        code, lines, err = result
        verdicts = self.verdicts(lines)
        self.assertEqual(code, 1, (lines, err))
        for other in range(1, 6):
            if other != number:
                self.assertEqual(verdicts[other], others, lines)
        self.assertTrue(verdicts[number].startswith("fail: "), lines)
        self.assertIn(message, verdicts[number])
        self.assertNotIn("Traceback", err)
        return verdicts[number], err


class RealSuite(RunnerCase):
    """The five tests of the repository, with a stand-in toolchain."""

    def manifest(self):
        with open(os.path.join(SUITE, "tests.json"), encoding="utf-8") as f:
            return {test["id"]: test for test in json.load(f)["tests"]}

    def expected(self, test):
        with open(os.path.join(SUITE, test["dir"], test["expected"]), encoding="utf-8") as f:
            return f.read()

    def make_real_toolchain(self, **changed):
        programs = {test["module"]: printing(self.expected(test)) for test in self.manifest().values()}
        programs.update(changed)
        self.make_toolchain(programs)

    def test_absent_toolchain_reports_not_built_for_all_five(self):
        code, lines, err = self.run_runner("--toolchain", os.path.join(self.tmp, "nothing-here"))
        self.assertEqual(lines, ["1 selector-perform: not built", "2 objc-interop: not built", "3 bridging: not built",
                                 "4 ios-conditions: not built", "5 combine-piece: not built"])
        self.assertEqual(code, 3)
        self.assertIn(os.path.join(self.tmp, "nothing-here", "usr", "bin", "swiftc"), err)

    def test_all_five_pass_when_the_programs_print_the_expected_files(self):
        self.make_real_toolchain()
        code, lines, err = self.run_runner("--toolchain", self.toolchain)
        self.assertEqual(lines, ["1 selector-perform: pass", "2 objc-interop: pass", "3 bridging: pass",
                                 "4 ios-conditions: pass", "5 combine-piece: pass"])
        self.assertEqual((code, err), (0, ""))

    def test_each_expected_file_is_compared(self):
        for number, test in self.manifest().items():
            with self.subTest(test=number):
                shutil.rmtree(self.toolchain, ignore_errors=True)
                self.make_real_toolchain(**{test["module"]: printing(self.expected(test) + "one line more\n")})
                self.assert_only_failure(self.run_runner("--toolchain", self.toolchain), number, "differs from expected.txt")

    def test_every_listed_source_reaches_the_compilers(self):
        self.make_real_toolchain()
        code, _, _ = self.run_runner("--toolchain", self.toolchain)
        self.assertEqual(code, 0)
        log = self.log()
        manifest = self.manifest()
        for number in (1, 3, 4, 5):
            test = manifest[number]
            calls = [entry for entry in log if "-module-name" in entry["args"]
                     and entry["args"][entry["args"].index("-module-name") + 1] == test["module"]]
            self.assertEqual(len(calls), 1, test["module"])
            self.assertEqual(calls[0]["tool"], "swiftc")
            sources = sorted(arg for arg in calls[0]["args"] if arg.endswith(".swift"))
            self.assertEqual(sources, sorted(os.path.join(SUITE, test["dir"], name) for name in test["swift"]))
            self.assertNotIn("-c", calls[0]["args"])
        self.assertEqual(sorted(manifest[4]["swift"]), ["OSCondition.swift", "UIKitCondition.swift", "main.swift"])
        self.assertEqual(sorted(manifest[5]["swift"]), ["MiniCombine.swift", "main.swift"])

        interop = manifest[2]
        directory = os.path.join(SUITE, interop["dir"])
        swift, clang, link = [entry for entry in log if entry not in
                              [e for e in log if "-module-name" in e["args"] and "-c" not in e["args"]]]
        self.assertEqual((swift["tool"], clang["tool"], link["tool"]), ("swiftc", "clang", "swiftc"))
        self.assertIn("-c", swift["args"])
        self.assertEqual(sorted(arg for arg in swift["args"] if arg.endswith(".swift")),
                         sorted(os.path.join(directory, name) for name in interop["swift"]))
        self.assertEqual(swift["args"][swift["args"].index("-import-objc-header") + 1], os.path.join(directory, "Bridging.h"))
        header = swift["args"][swift["args"].index("-emit-objc-header-path") + 1]
        self.assertEqual(os.path.basename(header), "Interop-Swift.h")
        self.assertIn(os.path.join(directory, "NAObjCCounter.m"), clang["args"])
        self.assertIn("-fobjc-arc", clang["args"])
        includes = [clang["args"][i + 1] for i, arg in enumerate(clang["args"]) if arg == "-I"]
        self.assertEqual(includes, [os.path.dirname(header), directory])
        self.assertEqual(len([arg for arg in link["args"] if arg.endswith(".o")]), 2)

    def test_sources_carry_the_license_header(self):
        checked = 0
        for test in self.manifest().values():
            for name in test["swift"] + test.get("objc", []) + test.get("headers", []):
                with open(os.path.join(SUITE, test["dir"], name), encoding="utf-8") as f:
                    self.assertEqual(f.readline(), "// SPDX-License-Identifier: Apache-2.0\n", name)
                checked += 1
        self.assertEqual(checked, 12)


class OfficialToolchain(RunnerCase):
    """Test 5 of the repository, built and run by the runner with the pinned official toolchain."""

    BUILD_TIMEOUT = 900

    def setUp(self):
        super().setUp()
        with open(os.path.join(os.path.dirname(SUITE), "SWIFT_VERSION"), encoding="utf-8") as f:
            self.version = f.read().strip()
        self.assertRegex(self.version, r"\A[0-9]+(\.[0-9]+)+\Z")
        home = os.environ.get("NASHI_TOOLCHAIN_DIR") or os.path.join(os.path.expanduser("~"), ".local", "toolchains")
        self.official = os.path.join(home, "swift-%s-RELEASE-ubuntu24.04-%s" % (self.version, os.uname().machine))
        self.swiftc = os.path.join(self.official, "usr", "bin", "swiftc")
        self.assertTrue(os.path.isfile(self.swiftc) and os.access(self.swiftc, os.X_OK),
                        "the pinned official toolchain is not installed: no executable %s" % self.swiftc)

    def run_official(self, *args):
        code, lines, err = self.run_runner("--toolchain", self.official, *args, timeout=self.BUILD_TIMEOUT)
        self.assertNotIn("Traceback", err)
        return code, self.verdicts(lines), err

    def copy_of_the_suite(self):
        """A copy of the repository's suite in which a test may change test 5; returns the directory of test 5."""
        with open(os.path.join(SUITE, "tests.json"), encoding="utf-8") as f:
            manifest = json.load(f)
        os.mkdir(self.suite)
        shutil.copyfile(os.path.join(SUITE, "tests.json"), os.path.join(self.suite, "tests.json"))
        for test in manifest["tests"]:
            os.mkdir(os.path.join(self.suite, test["dir"]))
            for name in test["swift"] + test.get("objc", []) + test.get("headers", []) + [test["expected"]]:
                shutil.copyfile(os.path.join(SUITE, test["dir"], name), os.path.join(self.suite, test["dir"], name))
        return os.path.join(self.suite, manifest["tests"][4]["dir"])

    def test_the_compiler_is_the_pinned_release(self):
        result = subprocess.run([self.swiftc, "--version"], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                stderr=subprocess.PIPE, timeout=120)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertRegex(result.stdout.decode("utf-8", errors="replace"),
                         r"Swift version %s \(swift-%s-RELEASE\)" % (re.escape(self.version), re.escape(self.version)))

    def test_test_5_builds_and_prints_its_expected_file(self):
        code, verdicts, err = self.run_official()
        self.assertEqual(verdicts[5], "pass", err)
        self.assertIn(code, (0, 1), err)
        self.assertNotIn("5 combine-piece", err)

    def test_the_copy_of_the_suite_passes_test_5_unchanged(self):
        self.copy_of_the_suite()
        _, verdicts, err = self.run_official("--suite", self.suite)
        self.assertEqual(verdicts[5], "pass", err)

    def test_another_expected_file_fails_the_real_build_of_test_5(self):
        expected = os.path.join(self.copy_of_the_suite(), "expected.txt")
        with open(expected, encoding="utf-8") as f:
            lines = f.read().splitlines(keepends=True)
        self.assertEqual(lines[-1], "14 checks, 0 failed\n")
        changes = {"a failed check": lines[:-1] + ["14 checks, 1 failed\n"], "the first line removed": lines[1:],
                   "one line more": lines + ["ok one check more\n"]}
        for name, changed in changes.items():
            with self.subTest(changed=name):
                self.write(expected, "".join(changed))
                code, verdicts, err = self.run_official("--suite", self.suite)
                self.assertEqual(code, 1, err)
                self.assertTrue(verdicts[5].startswith("fail: "), verdicts)
                self.assertIn("differs from expected.txt", verdicts[5])

    def test_a_source_of_test_5_that_does_not_compile_fails_it(self):
        directory = self.copy_of_the_suite()
        with open(os.path.join(directory, "MiniCombine.swift"), "a", encoding="utf-8") as f:
            f.write("let notAnInteger: Int = \"text\"\n")
        code, verdicts, err = self.run_official("--suite", self.suite)
        self.assertEqual(code, 1, err)
        self.assertTrue(verdicts[5].startswith("fail: swiftc exited with status 1"), verdicts)
        self.assertIn("MiniCombine.swift", verdicts[5])
        self.assertIn("error:", verdicts[5])


class Wiring(unittest.TestCase):
    def test_make_check_runs_this_file(self):
        root = os.path.dirname(os.path.dirname(SUITE))
        for target in ("lint", "check"):
            with self.subTest(target=target):
                result = subprocess.run(["make", "--no-print-directory", "-n", target], cwd=root, stdin=subprocess.DEVNULL,
                                        stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertIn("python3 toolchain/acceptance/runner-tests/test_run.py", result.stdout.decode("utf-8").splitlines())


class Verdicts(RunnerCase):
    def setUp(self):
        super().setUp()
        self.make_suite()

    def test_all_pass_exits_zero(self):
        self.make_toolchain()
        code, lines, err = self.run_fixture()
        self.assertEqual(lines, ["1 one: pass", "2 two: pass", "3 three: pass", "4 four: pass", "5 five: pass"])
        self.assertEqual((code, err), (0, ""))

    def test_any_single_failure_exits_one(self):
        for number in range(1, 6):
            with self.subTest(test=number):
                shutil.rmtree(self.toolchain, ignore_errors=True)
                self.make_toolchain({"M%d" % number: printing("something else\n")})
                self.assert_only_failure(self.run_fixture(), number, "differs from expected.txt at line 1")

    def test_wrong_line_is_named_with_both_texts(self):
        self.make_toolchain({"M2": printing("two\nlimes\n")})
        line, err = self.assert_only_failure(self.run_fixture(), 2, 'at line 2: expected "lines", got "limes"')
        self.assertIn("  | limes", err)

    def test_missing_final_line_fails(self):
        self.make_toolchain({"M2": printing("two\n")})
        self.assert_only_failure(self.run_fixture(), 2, 'at line 2: expected "lines", got the end of the output')

    def test_extra_line_fails(self):
        self.make_toolchain({"M1": printing("one\ntwo\n")})
        self.assert_only_failure(self.run_fixture(), 1, 'at line 2: expected the end of the output, got "two"')

    def test_missing_final_newline_fails(self):
        self.make_toolchain({"M1": "#!/bin/sh\nprintf one\n"})
        line, _ = self.assert_only_failure(self.run_fixture(), 1, "differs")
        self.assertEqual(line, 'fail: the output differs from expected.txt at line 1: expected "one", '
                               'got "one" without a newline at its end')

    def test_missing_final_newline_of_a_later_line_fails(self):
        self.make_toolchain({"M2": "#!/bin/sh\nprintf 'two\\nlines'\n"})
        line, _ = self.assert_only_failure(self.run_fixture(), 2, "differs")
        self.assertEqual(line, 'fail: the output differs from expected.txt at line 2: expected "lines", '
                               'got "lines" without a newline at its end')

    def test_extra_final_newline_fails(self):
        self.make_toolchain({"M1": printing("one\n\n")})
        line, _ = self.assert_only_failure(self.run_fixture(), 1, "differs")
        self.assertEqual(line, "fail: the output differs from expected.txt at line 2: expected the end of the output, "
                               "got an empty line")

    def test_expected_blank_line_that_is_missing_fails(self):
        self.write(os.path.join(self.suite, "t1", "expected.txt"), "one\n\n")
        self.make_toolchain()
        line, _ = self.assert_only_failure(self.run_fixture(), 1, "differs")
        self.assertEqual(line, "fail: the output differs from expected.txt at line 2: expected an empty line, "
                               "got the end of the output")

    def test_expected_file_without_a_final_newline_is_compared_byte_for_byte(self):
        self.write(os.path.join(self.suite, "t1", "expected.txt"), "one")
        self.make_toolchain()
        line, _ = self.assert_only_failure(self.run_fixture(), 1, "differs")
        self.assertEqual(line, 'fail: the output differs from expected.txt at line 1: expected "one" without a newline '
                               'at its end, got "one"')

    def test_no_two_sides_of_a_difference_read_the_same(self):
        for output in ("one", "one\n\n", "one\n\n\n", "\none\n", "\n", "one\none\n", "one\r\n"):
            with self.subTest(output=output):
                shutil.rmtree(self.toolchain, ignore_errors=True)
                self.make_toolchain({"M1": "#!/bin/sh\nprintf '%s'\n" % output.replace("\n", "\\n").replace("\r", "\\r")})
                line, _ = self.assert_only_failure(self.run_fixture(), 1, "differs")
                match = re.match(r"fail: the output differs from expected\.txt at line \d+: expected (.+), got (.+)\Z", line)
                self.assertIsNotNone(match, line)
                self.assertNotEqual(match.group(1), match.group(2), line)

    def test_difference_in_text_the_stream_cannot_encode_is_still_a_fail_line(self):
        environments = {"ascii": {"PYTHONIOENCODING": "ascii"},
                        "the C locale": {"LC_ALL": "C", "PYTHONUTF8": "0", "PYTHONCOERCECLOCALE": "0", "PYTHONIOENCODING": ""},
                        "latin-1": {"PYTHONIOENCODING": "latin-1"}}
        self.make_toolchain({"M3": printing("three 梨 é\n"), "M4": printing("for\n")})
        for name, env in environments.items():
            with self.subTest(stream=name):
                code, lines, err = self.run_fixture(env=env, encoding="latin-1" if name == "latin-1" else "ascii")
                kept = "é" if name == "latin-1" else "\\xe9"
                self.assertEqual(lines, ["1 one: pass", "2 two: pass",
                                         '3 three: fail: the output differs from expected.txt at line 1: '
                                         'expected "three \\u68a8", got "three \\u68a8 %s"' % kept,
                                         '4 four: fail: the output differs from expected.txt at line 1: '
                                         'expected "four", got "for"', "5 five: pass"])
                self.assertEqual(code, 1)
                self.assertNotIn("Traceback", err)
                self.assertIn("  | three \\u68a8 %s" % kept, err)

    def test_text_the_stream_can_encode_is_not_escaped(self):
        self.make_toolchain({"M3": printing("three 梨 é\n")})
        line, err = self.assert_only_failure(self.run_fixture(env={"PYTHONIOENCODING": "utf-8"}), 3,
                                             'expected "three 梨", got "three 梨 é"')
        self.assertIn("  | three 梨 é", err)

    def test_trailing_space_fails(self):
        self.make_toolchain({"M1": printing("one \n")})
        self.assert_only_failure(self.run_fixture(), 1, 'expected "one", got "one "')

    def test_no_output_fails(self):
        self.make_toolchain({"M5": "#!/bin/sh\nexit 0\n"})
        self.assert_only_failure(self.run_fixture(), 5, 'at line 1: expected "five", got the end of the output')

    def test_right_output_with_a_failing_exit_status_fails(self):
        self.make_toolchain({"M3": printing("three 梨\n") + "echo 'Fatal error: went wrong' >&2\nexit 7\n"})
        self.assert_only_failure(self.run_fixture(), 3, "the program exited with status 7: Fatal error: went wrong")

    def test_right_output_then_a_signal_fails(self):
        self.make_toolchain({"M3": printing("three 梨\n") + "kill -ILL $$\n"})
        self.assert_only_failure(self.run_fixture(), 3, "the program was killed by SIGILL")

    def test_output_on_standard_error_does_not_count(self):
        self.make_toolchain({"M1": "#!/bin/sh\necho one >&2\n"})
        self.assert_only_failure(self.run_fixture(), 1, 'at line 1: expected "one", got the end of the output')

    def test_compile_error_is_reported_with_the_compilers_diagnostic(self):
        self.make_toolchain()
        self.write(os.path.join(self.toolchain, "compile-error", "M4"),
                   "main.swift:1:1: warning: unused\nA.swift:7:8: error: os(iOS) is false for this target\nnote: more\n")
        line, err = self.assert_only_failure(self.run_fixture(), 4, "swiftc exited with status 1: A.swift:7:8: error: os(iOS) is false for this target")
        self.assertIn("  | main.swift:1:1: warning: unused", err)
        self.assertIn("  | note: more", err)

    def test_error_after_more_warnings_than_are_shown_is_the_diagnostic(self):
        self.make_toolchain()
        warning = "x.swift:1:1: warning: w\n"
        self.write(os.path.join(self.toolchain, "compile-error", "M1"),
                   "first.swift:1:1: warning: the first line\n" + warning * 4000 + "x.swift:9:9: error: the real one\n"
                   + "x.swift:9:9: note: beside the real one\n" + warning * 8000 + "last.swift:1:1: warning: the last line\n")
        line, err = self.assert_only_failure(self.run_fixture(), 1, "swiftc exited")
        self.assertEqual(line, "fail: swiftc exited with status 1: x.swift:9:9: error: the real one")
        shown = [text for text in err.splitlines() if text.startswith("  | ")]
        self.assertIn("  | first.swift:1:1: warning: the first line", shown)
        self.assertIn("  | x.swift:9:9: error: the real one", shown)
        self.assertIn("  | x.swift:9:9: note: beside the real one", shown)
        self.assertIn("  | last.swift:1:1: warning: the last line", shown)
        left_out = [int(re.match(r"  \| \.\.\. (\d+) bytes of the output are not shown here \.\.\.\Z", text).group(1))
                    for text in shown if "are not shown here" in text]
        self.assertEqual(len(left_out), 2, left_out)
        size = os.path.getsize(os.path.join(self.toolchain, "compile-error", "M1"))
        self.assertEqual(sum(left_out), size - 3 * 65536)
        self.assertLess(len(err), 4 * 65536)

    def test_error_far_into_one_endless_line_does_not_exhaust_memory_or_match(self):
        self.make_toolchain()
        self.write(os.path.join(self.toolchain, "compile-error", "M1"), "w" * 200000 + ": error: inside a line\n")
        line, _ = self.assert_only_failure(self.run_fixture(), 1, "swiftc exited with status 1: www")
        self.assertNotIn("inside a line", line)

    def test_warning_is_not_taken_for_the_error(self):
        self.make_toolchain()
        for text in ("errors.swift:1:1: warning: unused\nb.swift:2:2: error: the real one\n",
                     "a.swift:1:1: warning: this will be an error: in Swift 7\nb.swift:2:2: error: the real one\n",
                     "a.swift:1:1: note: error: quoted\nb.swift:2:2: error: the real one\n",
                     "an error occurred, see below\nb.swift:2:2: error: the real one\n",
                     "warning: w\nerror: the real one\n",
                     "warning: w\nclang: error: the real one\n",
                     "warning: w\nb.h:1:10: fatal error: the real one\n"):
            with self.subTest(text=text):
                self.write(os.path.join(self.toolchain, "compile-error", "M1"), text)
                line, _ = self.assert_only_failure(self.run_fixture(), 1, "swiftc exited")
                self.assertEqual(line, "fail: swiftc exited with status 1: " + text.splitlines()[1])

    def test_failed_build_without_an_error_line_reports_its_first_line(self):
        self.make_toolchain()
        self.write(os.path.join(self.toolchain, "compile-error", "M1"), "\n  errors.swift:1:1: warning: only this\nmore\n")
        line, _ = self.assert_only_failure(self.run_fixture(), 1, "swiftc exited")
        self.assertEqual(line, "fail: swiftc exited with status 1: errors.swift:1:1: warning: only this")

    def test_failed_build_that_prints_nothing_says_so(self):
        self.make_toolchain()
        self.write(os.path.join(self.toolchain, "compile-error", "M1"), "")
        line, _ = self.assert_only_failure(self.run_fixture(), 1, "swiftc exited")
        self.assertEqual(line, "fail: swiftc exited with status 1: it printed no diagnostic")

    def test_compile_error_of_the_mixed_test_is_reported(self):
        self.make_toolchain()
        self.write(os.path.join(self.toolchain, "compile-error", "M2"), "Other.swift:1:1: error: cannot find 'NSObject' in scope\n")
        self.assert_only_failure(self.run_fixture(), 2, "error: cannot find 'NSObject' in scope")

    def test_diagnostic_stays_on_one_line(self):
        self.make_toolchain()
        with open(os.path.join(self.toolchain, "compile-error", "M1"), "wb") as f:
            f.write(b"x.swift: error: bad \x1b[31m\xff byte\ttab " + b"y" * 5000 + b"\n")
        code, lines, err = self.run_fixture()
        line = self.verdicts(lines)[1]
        self.assertEqual(code, 1)
        self.assertIn("error: bad \\x1b[31m", line)
        self.assertIn("\\t", line)
        self.assertNotIn("\x1b", lines[0])
        self.assertLessEqual(len(lines[0]), 320)

    def test_compiler_that_writes_no_executable_fails(self):
        self.make_toolchain({"M1": None})
        self.assert_only_failure(self.run_fixture(), 1, "the build succeeded but produced no executable")

    def test_compiler_that_writes_a_file_that_cannot_be_run_fails(self):
        self.make_toolchain()
        self.write(os.path.join(self.toolchain, "mode"), "644")
        code, lines, _ = self.run_fixture()
        verdicts = self.verdicts(lines)
        self.assertEqual(code, 1)
        for number in range(1, 6):
            self.assertIn("fail: the build succeeded but what it produced is not an executable file", verdicts[number])

    def test_program_that_is_no_program_fails(self):
        self.make_toolchain({"M1": "\x7fnot a program\n"})
        self.assert_only_failure(self.run_fixture(), 1, "the built program could not be started")

    def test_timeout_fails_and_kills_what_the_program_started(self):
        pid_file = os.path.join(self.tmp, "pid")
        self.make_toolchain({"M1": "#!/bin/sh\nsleep 300 &\necho $! > '%s'\nsleep 300\n" % pid_file})
        started = time.monotonic()
        self.assert_only_failure(self.run_fixture("--timeout", "1"), 1, "the program did not finish within 1 seconds")
        self.assertLess(time.monotonic() - started, 60)
        self.assert_gone(pid_file)

    def test_passing_program_cannot_leave_a_process_behind(self):
        pid_file = os.path.join(self.tmp, "pid")
        self.make_toolchain({"M1": "#!/bin/sh\nsleep 300 >/dev/null 2>&1 &\necho $! > '%s'\necho one\n" % pid_file})
        code, lines, _ = self.run_fixture()
        self.assertEqual((code, self.verdicts(lines)[1]), (0, "pass"))
        self.assert_gone(pid_file)

    def assert_gone(self, pid_file):
        with open(pid_file) as f:
            pid = int(f.read())
        deadline = time.monotonic() + 10
        while time.monotonic() < deadline:
            try:
                os.kill(pid, 0)
            except ProcessLookupError:
                return
            with open("/proc/%d/stat" % pid) as f:
                if f.read().rsplit(")", 1)[1].split()[0] == "Z":
                    return
            time.sleep(0.05)
        os.kill(pid, 9)
        self.fail("the process %d the test program started is still running" % pid)

    def test_build_timeout_fails(self):
        self.make_toolchain()
        self.write(os.path.join(self.toolchain, "usr", "bin", "swiftc"), "#!/bin/sh\nsleep 300\n", 0o755)
        code, lines, _ = self.run_fixture("--build-timeout", "0.5")
        verdicts = self.verdicts(lines)
        self.assertEqual(code, 1)
        for number in range(1, 6):
            self.assertIn("fail: swiftc did not finish within 0.5 seconds", verdicts[number])

    def test_endless_output_is_cut_off_and_fails(self):
        self.make_toolchain({"M1": "#!/bin/sh\necho one\nexec cat /dev/zero\n"})
        started = time.monotonic()
        self.assert_only_failure(self.run_fixture(), 1, "the program was killed by SIGXFSZ")
        self.assertLess(time.monotonic() - started, 50)

    def test_endless_diagnostics_are_cut_off_and_fail(self):
        self.make_toolchain({"M1": "#!/bin/sh\necho one\nexec cat /dev/zero >&2\n"})
        self.assert_only_failure(self.run_fixture(), 1, "the program was killed by SIGXFSZ")

    def test_program_runs_in_an_empty_directory_without_input(self):
        self.make_toolchain({"M1": "#!/bin/sh\nread line && echo got input\nls -A | wc -l | tr -d ' '\n"})
        self.write(os.path.join(self.suite, "t1", "expected.txt"), "0\n")
        code, lines, _ = self.run_fixture()
        self.assertEqual((code, self.verdicts(lines)[1]), (0, "pass"))


class Commands(RunnerCase):
    def setUp(self):
        super().setUp()
        self.make_suite()
        self.make_toolchain()

    def test_mixed_test_is_built_in_three_steps_in_order(self):
        self.assertEqual(self.run_fixture()[0], 0)
        calls = [entry for entry in self.log() if entry["tool"] == "clang" or "-module-name" not in entry["args"]
                 or entry["args"][entry["args"].index("-module-name") + 1] == "M2"]
        self.assertEqual([entry["tool"] for entry in calls], ["swiftc", "clang", "swiftc"])
        directory = os.path.join(self.suite, "t2")
        self.assertIn("-c", calls[0]["args"])
        self.assertEqual(calls[0]["args"][calls[0]["args"].index("-import-objc-header") + 1], os.path.join(directory, "Bridge.h"))
        self.assertEqual(os.path.basename(calls[0]["args"][calls[0]["args"].index("-emit-objc-header-path") + 1]), "M2-Swift.h")
        self.assertEqual([arg for arg in calls[0]["args"] if arg.endswith(".swift")],
                         [os.path.join(directory, "main.swift"), os.path.join(directory, "Other.swift")])
        self.assertIn(os.path.join(directory, "Thing.m"), calls[1]["args"])
        self.assertEqual([arg for arg in calls[2]["args"] if arg.endswith(".swift")], [])

    def test_flags_and_target_reach_the_right_commands(self):
        code, _, _ = self.run_fixture("--target", "arm64-nashi-linux", "--swiftc-flag=-DSWIFT_SIDE", "--swiftc-flag=-g",
                                      "--clang-flag=-DCLANG_SIDE", "--link-flag=-lobjc")
        self.assertEqual(code, 0)
        log = self.log()
        self.assertEqual(len(log), 7)
        for entry in log:
            args = entry["args"]
            if entry["tool"] == "clang":
                self.assertIn("--target=arm64-nashi-linux", args)
                self.assertIn("-DCLANG_SIDE", args)
                self.assertNotIn("-DSWIFT_SIDE", args)
                self.assertNotIn("-lobjc", args)
            else:
                self.assertEqual(args[args.index("-target") + 1], "arm64-nashi-linux")
                self.assertLess(args.index("-DSWIFT_SIDE"), args.index("-g"))
                self.assertNotIn("-DCLANG_SIDE", args)
                self.assertEqual("-lobjc" in args, "-c" not in args, args)

    def test_no_target_flag_without_target(self):
        self.assertEqual(self.run_fixture()[0], 0)
        for entry in self.log():
            self.assertNotIn("-target", entry["args"])
            self.assertEqual([arg for arg in entry["args"] if arg.startswith("--target")], [])

    def test_relative_paths_are_accepted(self):
        result = subprocess.run([sys.executable, RUN, "--suite", "suite", "--toolchain", "toolchain"], cwd=self.tmp,
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=dict(os.environ, TMPDIR=self.scratch))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(self.verdicts(result.stdout.decode().splitlines())), 5)


class Toolchains(RunnerCase):
    def setUp(self):
        super().setUp()
        self.make_suite()

    def assert_not_built(self, result):
        code, lines, err = result
        self.assertEqual(set(self.verdicts(lines).values()), {"not built"})
        self.assertEqual(code, 3)
        self.assertIn("no toolchain at", err)

    def test_missing_directory_is_not_built(self):
        self.assert_not_built(self.run_fixture())

    def test_empty_directory_is_not_built(self):
        os.mkdir(self.toolchain)
        self.assert_not_built(self.run_fixture())

    def test_file_in_place_of_the_directory_is_not_built(self):
        self.write(self.toolchain, "")
        self.assert_not_built(self.run_fixture())

    def test_default_toolchain_is_install_below_NASHI_TOOLCHAIN_DIR(self):
        self.make_toolchain()
        os.mkdir(os.path.join(self.tmp, "base"))
        os.rename(self.toolchain, os.path.join(self.tmp, "base", "install"))
        self.toolchain = os.path.join(self.tmp, "base", "install")
        code, lines, _ = self.run_runner("--suite", self.suite, env={"NASHI_TOOLCHAIN_DIR": os.path.join(self.tmp, "base")})
        self.assertEqual((code, set(self.verdicts(lines).values())), (0, {"pass"}))
        self.assertEqual(len(self.log()), 7)

    def test_default_toolchain_without_the_variable_is_below_the_home_directory(self):
        home = os.path.join(self.tmp, "home")
        os.mkdir(home)
        code, lines, err = self.run_runner("--suite", self.suite, env={"HOME": home})
        self.assertEqual((code, set(self.verdicts(lines).values())), (3, {"not built"}))
        self.assertIn(os.path.join(home, ".cache", "nashi-toolchain", "install", "usr", "bin", "swiftc"), err)

    def test_swiftc_as_a_link_to_the_compiler_is_used(self):
        self.make_toolchain()
        real = os.path.join(self.toolchain, "usr", "bin", "swift-frontend")
        os.rename(os.path.join(self.toolchain, "usr", "bin", "swiftc"), real)
        self.write(real, STAND_IN.replace("os.path.basename(sys.argv[0])", "'swiftc'"), 0o755)
        os.symlink("swift-frontend", os.path.join(self.toolchain, "usr", "bin", "swiftc"))
        self.assertEqual(self.run_fixture()[0], 0)

    def assert_all_fail(self, message):
        code, lines, _ = self.run_fixture()
        verdicts = self.verdicts(lines)
        self.assertEqual(code, 1)
        for number in range(1, 6):
            self.assertTrue(verdicts[number].startswith("fail: the toolchain's compiler cannot be run"), lines)
            self.assertIn(message, verdicts[number])

    def test_swiftc_that_is_not_executable_fails_every_test(self):
        self.make_toolchain()
        os.chmod(os.path.join(self.toolchain, "usr", "bin", "swiftc"), 0o644)
        self.assert_all_fail("is not executable")

    def test_swiftc_that_is_a_dangling_link_fails_every_test(self):
        self.make_toolchain(tools=("clang",))
        os.symlink("gone", os.path.join(self.toolchain, "usr", "bin", "swiftc"))
        self.assert_all_fail("is a dangling symbolic link")

    def test_swiftc_that_is_a_directory_fails_every_test(self):
        self.make_toolchain(tools=("clang",))
        os.mkdir(os.path.join(self.toolchain, "usr", "bin", "swiftc"))
        self.assert_all_fail("is a directory")

    def test_missing_clang_fails_only_the_test_with_objective_c(self):
        self.make_toolchain(tools=("swiftc",))
        self.assert_only_failure(self.run_fixture(), 2, "the toolchain has no usable clang")
        self.assertEqual([entry for entry in self.log() if "M2" in entry["args"]], [])


class SuiteFiles(RunnerCase):
    """What stands where a file or a directory of a test is expected fails that test, with or without a toolchain."""

    def setUp(self):
        super().setUp()
        self.make_suite()

    def both_ways(self, number, message):
        self.assert_only_failure(self.run_fixture(), number, message, others="not built")
        self.make_toolchain()
        self.assert_only_failure(self.run_fixture(), number, message)
        self.assertEqual([entry for entry in self.log() if "M%d" % number in entry["args"]], [])

    def test_missing_expected_file(self):
        os.remove(os.path.join(self.suite, "t3", "expected.txt"))
        self.both_ways(3, "t3/expected.txt is missing")

    def test_empty_expected_file(self):
        self.write(os.path.join(self.suite, "t3", "expected.txt"), "")
        self.both_ways(3, "t3/expected.txt states no expected output")

    def test_blank_expected_file(self):
        self.write(os.path.join(self.suite, "t3", "expected.txt"), "\n \n")
        self.both_ways(3, "t3/expected.txt states no expected output")

    def test_expected_file_that_is_a_link(self):
        os.rename(os.path.join(self.suite, "t3", "expected.txt"), os.path.join(self.tmp, "elsewhere.txt"))
        os.symlink(os.path.join(self.tmp, "elsewhere.txt"), os.path.join(self.suite, "t3", "expected.txt"))
        self.both_ways(3, "t3/expected.txt is a symbolic link, not a regular file")

    def test_expected_file_that_is_a_fifo_does_not_block(self):
        os.remove(os.path.join(self.suite, "t3", "expected.txt"))
        os.mkfifo(os.path.join(self.suite, "t3", "expected.txt"))
        self.both_ways(3, "t3/expected.txt is a FIFO, not a regular file")

    def test_expected_file_that_is_a_directory(self):
        os.remove(os.path.join(self.suite, "t3", "expected.txt"))
        os.mkdir(os.path.join(self.suite, "t3", "expected.txt"))
        self.both_ways(3, "t3/expected.txt is a directory, not a regular file")

    def test_expected_file_that_is_too_large(self):
        with open(os.path.join(self.suite, "t3", "expected.txt"), "wb") as f:
            f.truncate((1 << 20) + 1)
        self.both_ways(3, "t3/expected.txt is larger than 1048576 bytes")

    def test_missing_source(self):
        os.remove(os.path.join(self.suite, "t4", "A.swift"))
        self.both_ways(4, "t4/A.swift is missing")

    def test_source_that_is_a_link(self):
        os.remove(os.path.join(self.suite, "t4", "A.swift"))
        os.symlink("main.swift", os.path.join(self.suite, "t4", "A.swift"))
        self.both_ways(4, "t4/A.swift is a symbolic link, not a regular file")

    def test_source_that_differs_in_case_only(self):
        os.rename(os.path.join(self.suite, "t4", "A.swift"), os.path.join(self.suite, "t4", "a.swift"))
        self.both_ways(4, "t4/A.swift is missing (and 1 more)")

    def test_missing_header(self):
        os.remove(os.path.join(self.suite, "t2", "Thing.h"))
        self.both_ways(2, "t2/Thing.h is missing")

    def test_unlisted_file(self):
        self.write(os.path.join(self.suite, "t1", "Extra.swift"), "// not listed\n")
        self.both_ways(1, "t1/Extra.swift is not listed in tests.json")

    def test_unlisted_hidden_file(self):
        self.write(os.path.join(self.suite, "t1", ".hidden"), "")
        self.both_ways(1, "t1/.hidden is not listed in tests.json")

    def test_missing_directory(self):
        shutil.rmtree(os.path.join(self.suite, "t5"))
        self.both_ways(5, "the directory t5 is missing")

    def test_directory_that_is_a_link(self):
        os.rename(os.path.join(self.suite, "t5"), os.path.join(self.tmp, "moved"))
        os.symlink(os.path.join(self.tmp, "moved"), os.path.join(self.suite, "t5"))
        self.both_ways(5, "t5 is a symbolic link, not a directory")

    def test_directory_that_is_a_file(self):
        shutil.rmtree(os.path.join(self.suite, "t5"))
        self.write(os.path.join(self.suite, "t5"), "")
        self.both_ways(5, "t5 is a regular file, not a directory")

    def test_all_problems_of_a_test_reach_standard_error(self):
        os.remove(os.path.join(self.suite, "t2", "Thing.h"))
        os.remove(os.path.join(self.suite, "t2", "Thing.m"))
        _, err = self.assert_only_failure(self.run_fixture(), 2, "(and 1 more)", others="not built")
        self.assertIn("  | t2/Thing.m is missing", err)
        self.assertIn("  | t2/Thing.h is missing", err)


class Manifests(RunnerCase):
    """A suite that is not the five tests in the documented format gives no verdict at all: exit status 2."""

    def setUp(self):
        super().setUp()
        self.make_suite()
        self.make_toolchain()

    def changed(self, change):
        manifest = fixture_manifest()
        change(manifest)
        self.write_manifest(manifest)
        return self.run_fixture()

    def test_the_fixture_itself_is_accepted(self):
        self.assertEqual(self.changed(lambda m: None)[0], 0)

    def test_missing_manifest(self):
        os.remove(os.path.join(self.suite, "tests.json"))
        self.assert_no_verdict(self.run_fixture(), "tests.json is missing")

    def test_missing_suite(self):
        self.assert_no_verdict(self.run_runner("--suite", os.path.join(self.tmp, "none"), "--toolchain", self.toolchain),
                               "tests.json is missing")

    def test_manifest_that_is_a_link(self):
        os.rename(os.path.join(self.suite, "tests.json"), os.path.join(self.tmp, "real.json"))
        os.symlink(os.path.join(self.tmp, "real.json"), os.path.join(self.suite, "tests.json"))
        self.assert_no_verdict(self.run_fixture(), "tests.json is a symbolic link")

    def test_manifest_that_is_a_fifo_does_not_block(self):
        os.remove(os.path.join(self.suite, "tests.json"))
        os.mkfifo(os.path.join(self.suite, "tests.json"))
        self.assert_no_verdict(self.run_fixture(), "tests.json is a FIFO, not a regular file")

    def test_manifest_that_is_a_directory(self):
        os.remove(os.path.join(self.suite, "tests.json"))
        os.mkdir(os.path.join(self.suite, "tests.json"))
        self.assert_no_verdict(self.run_fixture(), "tests.json is a directory, not a regular file")

    def test_malformed_json(self):
        self.write_manifest('{"version": 1, "tests": [')
        self.assert_no_verdict(self.run_fixture(), "is not a JSON document")

    def test_invalid_utf8(self):
        with open(os.path.join(self.suite, "tests.json"), "wb") as f:
            f.write(b'{"version": 1, "tests": "\xff"}')
        self.assert_no_verdict(self.run_fixture(), "is not a JSON document")

    def test_empty_manifest(self):
        self.write_manifest("")
        self.assert_no_verdict(self.run_fixture(), "is not a JSON document")

    def test_deeply_nested_manifest(self):
        self.write_manifest("[" * 200000)
        self.assert_no_verdict(self.run_fixture(), "is not a JSON document")

    def test_duplicate_key(self):
        text = json.dumps(fixture_manifest()).replace('"module": "M3"', '"module": "M9", "module": "M3"')
        self.assertIn('"M9"', text)
        self.write_manifest(text)
        self.assert_no_verdict(self.run_fixture(), "the key 'module' occurs twice")

    def test_other_version(self):
        self.assert_no_verdict(self.changed(lambda m: m.update(version=2)), "version 2 is not the version 1")

    def test_version_of_another_type(self):
        for version in (True, 1.0, "1", None):
            with self.subTest(version=version):
                self.assert_no_verdict(self.changed(lambda m: m.update(version=version)), "is not the version 1")

    def test_extra_top_level_key(self):
        self.assert_no_verdict(self.changed(lambda m: m.update(extra=1)), "exactly the keys")

    def test_missing_test(self):
        for number in range(1, 6):
            with self.subTest(test=number):
                self.assert_no_verdict(self.changed(lambda m: m["tests"].pop(number - 1)), "has no test with the id %d" % number)

    def test_no_tests(self):
        self.assert_no_verdict(self.changed(lambda m: m.update(tests=[])), "has no test with the id 1, 2, 3, 4, 5")

    def test_duplicate_id(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"][4].update(id=4)), "the id 4 occurs twice")

    def test_ids_outside_one_to_five(self):
        for number in (0, 6, -1, True, 1.0, 5.5, 1e300, "1", None, [1]):
            with self.subTest(id=number):
                self.assert_no_verdict(self.changed(lambda m: m["tests"][0].update(id=number)),
                                       "test #1: the id %r is not one of [1, 2, 3, 4, 5]" % (number,))

    def test_infinite_id(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"][0].update(id=1e400)), "Infinity is not a JSON value")

    def test_sixth_test(self):
        def add(manifest):
            manifest["tests"].append(dict(manifest["tests"][0], id=6, name="six", dir="t6", module="M6"))
        self.assert_no_verdict(self.changed(add), "the id 6 is not one of")

    def test_unknown_key(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"][0].update(skip=True)), "unknown keys ['skip']")

    def test_missing_key(self):
        for key in ("id", "name", "dir", "module", "swift", "expected"):
            with self.subTest(key=key):
                self.assert_no_verdict(self.changed(lambda m: m["tests"][0].pop(key)), "lacks the keys ['%s']" % key)

    def test_names_that_leave_the_directory(self):
        for key, value in (("dir", "../t1"), ("dir", "/tmp"), ("dir", "."), ("dir", ".."), ("dir", ""), ("dir", "t1/x"),
                           ("expected", "../t3/expected.txt"), ("expected", ".hidden"), ("expected", 7),
                           ("name", "One"), ("name", "one two"), ("name", "one\ntwo"), ("name", ""),
                           ("module", "M-1"), ("module", "1M"), ("module", "M 1")):
            with self.subTest(key=key, value=value):
                self.assert_no_verdict(self.changed(lambda m: m["tests"][0].update({key: value})), "is not a valid '%s'" % key)

    def test_file_lists_must_be_plain_names_with_the_right_suffix(self):
        for key, value in (("swift", ["../t2/main.swift"]), ("swift", ["main.m"]), ("swift", "main.swift"), ("swift", [1]),
                           ("swift", [".swift"]), ("objc", ["Thing.swift"]), ("objc", ["sub/Thing.m"]), ("headers", ["Thing.hpp"])):
            with self.subTest(key=key, value=value):
                self.assert_no_verdict(self.changed(lambda m: m["tests"][1].update({key: value})), repr(key))

    def test_no_swift_source(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"][0].update(swift=[])), "names no Swift source")

    def test_bridging_header_must_be_a_listed_header(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"][1].update(bridging_header="Other.h")), "is not among")

    def test_file_named_twice(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"][3].update(swift=["main.swift", "A.swift", "a.swift"])),
                               "differ only in case")

    def test_file_with_the_name_of_the_generated_header(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"][1].update(headers=["Thing.h", "Bridge.h", "M2-Swift.h"])),
                               "the header generated for the module")

    def test_two_tests_in_one_directory(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"][2].update(dir="T1")), "two tests share one 'dir'")

    def test_two_tests_with_one_name(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"][2].update(name="one")), "two tests share one 'name'")

    def test_nan_in_the_manifest(self):
        self.write_manifest(json.dumps(fixture_manifest()).replace('"id": 1', '"id": NaN'))
        self.assert_no_verdict(self.run_fixture(), "NaN is not a JSON value")

    def test_nothing_was_compiled_for_a_refused_suite(self):
        self.assert_no_verdict(self.changed(lambda m: m["tests"].pop()), "has no test with the id 5")
        self.assertFalse(os.path.exists(os.path.join(self.toolchain, "log.jsonl")))


class CommandLine(RunnerCase):
    def setUp(self):
        super().setUp()
        self.make_suite()
        self.make_toolchain()

    def assert_usage(self, *args):
        code, lines, err = self.run_fixture(*args)
        self.assertEqual((code, lines), (2, []))
        self.assertIn("usage:", err)
        self.assertFalse(os.path.exists(os.path.join(self.toolchain, "log.jsonl")))

    def test_unknown_option(self):
        self.assert_usage("--skip", "3")

    def test_help_is_not_a_verdict(self):
        for option in ("--help", "-h"):
            with self.subTest(option=option):
                code, lines, err = self.run_fixture(option)
                self.assertEqual(code, 2)
                self.assertEqual([line for line in lines if LINE.match(line)], [])
                self.assertIn("usage:", "\n".join(lines))
                self.assertFalse(os.path.exists(os.path.join(self.toolchain, "log.jsonl")))

    def test_positional_argument(self):
        self.assert_usage("3")

    def test_abbreviated_option(self):
        self.assert_usage("--time", "5")

    def test_timeouts_that_are_not_usable_numbers(self):
        for option in ("--timeout", "--build-timeout"):
            for value in ("nan", "inf", "-inf", "0", "-1", "1e9", "soon", ""):
                with self.subTest(option=option, value=value):
                    self.assert_usage("%s=%s" % (option, value))

    def test_empty_toolchain_and_target(self):
        self.assert_usage("--toolchain=")
        self.assert_usage("--target=")


if __name__ == "__main__":
    unittest.main()
