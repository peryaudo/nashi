#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The two kinds of build of the Nashi target (harness/build-kinds.md)."""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
from pathlib import Path
import runpy
import sys
import tempfile
import types
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "harness"))
import build_kind
from target_modules import TARGET_SWIFT_MODULES, TARGET_TOOLS
import work_differences

sys.path.insert(0, str(ROOT / "tools/comparator"))
import test_conform


def load(path, name):
    loader = importlib.machinery.SourceFileLoader(name, str(path))
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(name, loader))
    loader.exec_module(module)
    return module


class Asked(unittest.TestCase):
    def test_full_is_the_kind_of_a_run_that_asks_for_none(self):
        self.assertEqual(build_kind.asked({}), "full")
        self.assertEqual(build_kind.asked({"NASHI_BUILD_KIND": ""}), "full")
        self.assertEqual(build_kind.asked({"NASHI_BUILD_KIND": "work"}), "work")

    def test_another_word_is_refused(self):
        with self.assertRaises(build_kind.Unusable):
            build_kind.asked({"NASHI_BUILD_KIND": "Work"})

    def test_a_work_build_optimizes_core_graphics_alone_and_a_full_build_every_module(self):
        modules = (*TARGET_TOOLS, *TARGET_SWIFT_MODULES, "Foundation", "FoundationEssentials")
        self.assertEqual({module for module in modules if build_kind.optimization("work", module) == "-O"}, {"CoreGraphics"})
        self.assertEqual({build_kind.optimization("work", module) for module in modules if module != "CoreGraphics"}, {"-Onone"})
        self.assertEqual({build_kind.optimization("full", module) for module in modules}, {"-O"})


# toolchain/build's answer to --work-usable, as a file beside it says it; test_build.py tests the answer.
STAND_IN = """import os, sys
with open(os.path.join(os.path.dirname(__file__), "answer")) as f:
    status, said = f.read().split(" ", 1)
assert sys.argv[1:] == ["--work-usable"]
sys.stderr.write(said)
sys.exit(int(status))
"""


class Effective(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / "toolchain").mkdir()
        (self.root / "toolchain/build").write_text(STAND_IN)

    def work(self, answer):
        (self.root / "toolchain/answer").write_text(answer)
        return build_kind.effective(self.tmp.name, {"NASHI_BUILD_KIND": "work"})

    def test_work_is_made_when_toolchain_build_says_it_can_be(self):
        self.assertEqual(self.work("0 "), ("work", None))

    def test_else_a_work_step_gets_full_and_what_toolchain_build_says(self):
        self.assertEqual(self.work("1 toolchain/build: built from other sources\n"),
                         ("full", "no usable compiler without assertions (built from other sources)"))
        self.assertEqual(self.work("3 "), ("full", "no usable compiler without assertions (toolchain/build ended with status 3)"))
        (self.root / "toolchain/build").unlink()
        self.assertEqual(build_kind.effective(self.tmp.name, {"NASHI_BUILD_KIND": "work"})[0], "full")

    def test_a_run_that_asks_for_full_asks_toolchain_build_nothing(self):
        self.assertEqual(build_kind.effective("/nowhere", {"NASHI_BUILD_KIND": "full"}), ("full", None))


class Switch(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.target = os.path.join(self.tmp.name, "nashi-target")

    def put(self, text):
        with open(os.path.join(self.target, "made"), "w") as f:
            f.write(text)

    def made(self):
        path = os.path.join(self.target, "made")
        return Path(path).read_text() if os.path.exists(path) else None

    def test_neither_kind_sees_what_the_other_made(self):
        build_kind.switch(self.target, "full")
        self.put("full")
        build_kind.switch(self.target, "work")
        self.assertIsNone(self.made())
        self.put("work")
        build_kind.switch(self.target, "full")
        self.assertEqual(self.made(), "full")
        build_kind.switch(self.target, "work")
        self.assertEqual(self.made(), "work")

    def test_what_is_staged_to_be_built_goes_with_the_path_and_not_with_the_kind(self):
        build_kind.switch(self.target, "work")
        stage = Path(self.target, "stage")
        stage.mkdir()
        (stage / "of-the-first").write_text("")
        build_kind.switch(self.target, "full")
        self.assertEqual(sorted(path.name for path in stage.iterdir()), ["of-the-first"])
        (stage / "of-the-first").rename(stage / "of-the-second")
        build_kind.switch(self.target, "work")
        self.assertEqual(sorted(path.name for path in stage.iterdir()), ["of-the-second"])
        (stage / "of-the-second").unlink()
        stage.rmdir()
        build_kind.switch(self.target, "full")
        self.assertFalse(stage.exists())

    def test_a_tree_from_before_there_were_kinds_is_full(self):
        os.makedirs(self.target)
        self.put("old")
        build_kind.switch(self.target, "work")
        self.assertIsNone(self.made())
        build_kind.switch(self.target, "full")
        self.assertEqual(self.made(), "old")

    def test_what_cannot_be_told_is_refused_and_left(self):
        build_kind.switch(self.target, "full")
        self.put("full")
        for make in (lambda: Path(self.target, "kind").write_text("fast"),
                     lambda: (Path(self.target, "kind").unlink(), os.symlink("made", os.path.join(self.target, "kind")))):
            make()
            with self.assertRaises(build_kind.Unusable):
                build_kind.switch(self.target, "work")
            self.assertEqual(self.made(), "full")

    def test_a_link_or_a_file_in_place_of_a_tree_is_refused(self):
        os.makedirs(os.path.join(self.tmp.name, "other"))
        os.symlink("other", self.target)
        with self.assertRaises(build_kind.Unusable):
            build_kind.switch(self.target, "full")
        os.unlink(self.target)
        Path(self.target).write_text("")
        with self.assertRaises(build_kind.Unusable):
            build_kind.switch(self.target, "full")
        os.unlink(self.target)
        Path(self.target + "-work").write_text("")
        with self.assertRaises(build_kind.Unusable):
            build_kind.switch(self.target, "work")

    def test_a_tree_in_the_way_of_the_one_put_aside_is_refused(self):
        build_kind.switch(self.target, "full")
        os.makedirs(self.target + "-full")
        with self.assertRaises(build_kind.Unusable):
            build_kind.switch(self.target, "work")


class Build(unittest.TestCase):
    def test_each_module_of_a_work_build_is_compiled_with_its_own_optimization(self):
        build = load(ROOT / "tools/build", "nashi_tools_build")
        flags = {"swiftc": "swiftc", "triple": "t", "swiftc_flags": [], "link_flags": []}
        for kind, wanted, other in (("work", "-Onone", "-O"), ("full", "-O", "-Onone")):
            build.KIND = kind
            command = build.swift_module("UIKit", ["a.swift"], "out", flags, 1, "log")
            self.assertIn(wanted, command)
            self.assertNotIn(other, command)
            self.assertEqual("-assert-config" in command, kind == "work")

    def test_no_build_of_the_frameworks_takes_the_unit_of_the_other_kind(self):
        frameworks = load(ROOT / "Sources/ObjCRuntime/build-frameworks", "nashi_build_frameworks")
        for kind, module, wanted in (("work", "CoreGraphics", ["-O", "-assert-config", "Release"]),
                                     ("work", "Foundation", ["-Onone", "-assert-config", "Release"]),
                                     ("full", "CoreGraphics", ["-O"]), ("full", "Foundation", ["-O"])):
            with mock.patch.object(frameworks, "kind_of_build", lambda: kind):
                self.assertEqual(frameworks.compile_options(module), wanted, (kind, module))


class TimeoutNote(unittest.TestCase):
    """What tools/conform says beside a probe that ran out of its time."""

    NOTE = "    this is a work build, which is not optimized: the time says nothing about a check; judge it with:\n"

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.tree = test_conform.Tree(self.tmp.name)
        self.tree.probe("M/A/slow", status="timeout", detail="it ran out of its time")
        self.tree.probe("M/A/wrong", actual=2)
        self.tree.probe("M/A/" + test_conform.SECRET, kind=test_conform.HOLDOUT, status="timeout", detail="it ran out of its time")
        self.conform = load(ROOT / "tools/conform", "nashi_tools_conform")

    def said(self, tree_kind, on_target=("M/A",)):
        if tree_kind is not None:
            self.tree.write(self.tree.path(".build", "nashi-target", "kind"), tree_kind)
        else:
            os.makedirs(self.tree.path(".build", "nashi-target"), exist_ok=True)
        session = types.SimpleNamespace(results=self.tree.results, target_areas=frozenset(on_target), left_out=frozenset(), close=lambda: None)
        out = io.StringIO()
        with mock.patch.object(self.conform, "run_probes", lambda *args, **kwargs: (session, None)), \
                mock.patch.object(self.conform, "regressions", lambda *args, **kwargs: []), \
                mock.patch.object(self.conform, "refused_command", lambda root: False), \
                contextlib.redirect_stdout(out):
            # The root is said after the parse, so that the run is this tree's own.
            with mock.patch.object(self.conform, "HERE", self.tree.path("tools")):
                self.assertEqual(self.conform.main(["--holdout", "--no-write"]), 1)
        return out.getvalue()

    def test_a_timeout_on_a_work_build_names_the_command_that_judges_it(self):
        out = self.said("work")
        self.assertIn('FAIL M/A/slow\n    the probe did not finish on Linux: status "timeout" "it ran out of its time"\n'
                      + self.NOTE + "    NASHI_BUILD_KIND=full make conform FILTER=M/A/slow\n", out)
        self.assertEqual(out.count("NASHI_BUILD_KIND"), 1)
        self.assertNotIn(test_conform.SECRET, out)

    def test_a_run_on_a_full_build_prints_what_it_prints_without_the_note(self):
        work = self.said("work")
        note = self.NOTE + "    NASHI_BUILD_KIND=full make conform FILTER=M/A/slow\n"
        for kind in ("full", None):
            if kind is None:
                os.remove(self.tree.path(".build", "nashi-target", "kind"))
            self.assertEqual(self.said(kind), work.replace(note, ""), kind)

    def test_a_probe_of_an_area_not_built_for_the_target_gets_no_note(self):
        self.assertNotIn("NASHI_BUILD_KIND", self.said("work", on_target=()))

    def test_a_listed_probe_that_ran_out_of_its_time_gets_the_note_too(self):
        violation = {"id": "M/A/slow", "set": test_conform.PUBLIC, "result": "FAIL",
                     "details": [self.conform.judge.TIMED_OUT + '"x"']}
        report = types.SimpleNamespace(entries=[], areas={}, ratchet=[violation], overfit=[], problems=[], pending_moves=set(),
                                       ok=lambda: False)
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            self.conform.print_report(report, "changed", False, unoptimized=frozenset({"M/A"}))
        self.assertIn(self.NOTE + "    NASHI_BUILD_KIND=full make conform FILTER=M/A/slow\n", out.getvalue())


class Callers(unittest.TestCase):
    def test_only_a_work_step_asks_for_the_work_build(self):
        with mock.patch.dict(os.environ, NASHI_BUILD_KIND="work"):
            runner = runpy.run_path(str(ROOT / "harness/agent-run"))
            for role in ("planner", "spec-author", "probe-author", "reviewer"):
                self.assertEqual(runner["child_env"](role)["NASHI_BUILD_KIND"], "full", role)
        with mock.patch.dict(os.environ, NASHI_BUILD_KIND="full"):
            self.assertEqual(runner["child_env"]("implementer")["NASHI_BUILD_KIND"], "work")


class Differences(unittest.TestCase):
    SUITES = "conformance/ProbeKit/check-suites RegistryTests"
    CHECKED = ("tools/conform --changed UIKit", 1,
               "FAIL UIKit/UIView/one\n    differs\nFAIL UIKit/UIView/two\nTRAP UIKit/UIView/three\n"
               "NO_GOLDEN UIKit/UIView/four\nUIKit/UIView: public 1/5 PASS (4 FAIL)\n")
    # What check-suites writes, standard error and standard output in one (check_log, show).
    NAMED = ("check-suites: the tests failed (log /w/.build/logs/1.log)\n"
             "check-suites: python tests account for NashiBuildTests.testSwiftPMBuildCommand\n"
             "check-suites: failed test case RegistryTests.testARow\n"
             "check-suites: failed test case Module.HostTests.testAHost\n"
             "check-suites: failed test case test_a (test_m.C.test_a)\n"
             "check-suites: failed test case test_b (test_m.C.test_b)\n"
             "check-suites: failed test case test_c (test_m.C.test_c)\n"
             "check-suites: the suite RegistryTests did not pass (log /w/.build/logs/1.log)\n")

    def report(self, results, answers, kind="work", wt="/wt"):
        self.commands, self.restored = [], []

        def run(tree, command):
            self.commands.append(command)
            return answers[command.split()[0]]

        return work_differences.report(wt, results, work=(kind, None), run=run, restore=lambda: self.restored.append(True))

    def test_only_a_probe_the_work_build_shows_passing_is_named_whatever_it_failed_as(self):
        said = ("PASS UIKit/UIView/one\nTRAP UIKit/UIView/two\nPASS UIKit/UIView/three\n"
                "QUARANTINED UIKit/UIView/four\nPASS UIKit/UIView/five\n")
        lines = self.report([self.CHECKED], {"tools/conform": (1, said)})
        self.assertEqual(lines, [work_differences.PREFIX + "UIKit/UIView/" + name for name in ("one", "three")])
        self.assertEqual(self.commands, ["tools/conform --filter UIKit/UIView --verbose --no-write"])
        self.assertEqual(self.restored, [True])

    def test_a_probe_the_rerun_says_nothing_of_is_not_named(self):
        self.assertEqual(self.report([self.CHECKED], {"tools/conform": (0, "")}), [])

    def test_the_cases_check_suites_names_run_again_and_those_the_log_shows_passing_are_named(self):
        command = "/usr/bin/python3 -B Tests/NashiBuildTests/run_tests.py --only test_m.C.test_a test_m.C.test_b test_m.C.test_c"
        log = ("Test Case 'RegistryTests.testARow' passed (0.3 seconds)\n"
               "Test Case 'HostTests.testAHost' failed (0.3 seconds)\n"
               "$ %s\ntest_a (test_m.C.test_a) ... printed by the test\nok\n" % command
               + "test_b (test_m.C.test_b) ... ERROR\ntest_c (test_m.C.test_c) ... skipped 'no device'\n" + "noise\n" * 300
               + "nashi-python-tests: failed test_b (test_m.C.test_b)\nnashi-python-tests: complete: 1 failed, each named\n"
               "\ntools/build: error: %s ended with status 1\n" % command)
        with tempfile.TemporaryDirectory() as tree:
            Path(tree, "run.log").write_text(log)
            said = "tools/build: tests failed (0 errors, 0 warnings; log %s/run.log); work build\n" % tree
            lines = self.report([(self.SUITES, 1, self.NAMED)], {"tools/build": (1, said)}, wt=tree)
        self.assertEqual(lines, [work_differences.PREFIX + name for name in ("RegistryTests/testARow", "test_m.C.test_a")])
        self.assertEqual(self.commands, ["tools/build --test --only test_m.C.test_a,test_m.C.test_b,test_m.C.test_c,"
                                         "HostTests/testAHost,RegistryTests/testARow"])

    def test_a_python_run_that_does_not_name_every_failure_shows_no_test_passing(self):
        command = "/usr/bin/python3 -B Tests/NashiBuildTests/run_tests.py --only test_m.C.test_a"
        log = "$ %s\nTraceback\n\ntools/build: error: %s ended with status 2\n" % (command, command)
        self.assertEqual(work_differences.passed_tests(log, {"test_m.C.test_a"}, set()), set())
        self.assertEqual(work_differences.passed_tests("$ %s\nOK\n" % command, {"test_m.C.test_a"}, set()), {"test_m.C.test_a"})
        self.assertEqual(work_differences.passed_tests("", {"test_m.C.test_a"}, set()), set())

    def test_the_names_are_those_check_suites_writes(self):
        check = runpy.run_path(str(ROOT / "conformance/ProbeKit/check-suites"))
        said = []
        with tempfile.TemporaryDirectory() as tree, mock.patch.dict(check["check_log"].__globals__, say=lambda line: said.append("check-suites: " + line)):
            log = Path(tree, "build.log")
            log.write_text("Test Suite 'RegistryTests' started at x\nTest Case 'RegistryTests.testARow' failed (1.0 seconds)\n"
                           "Test Suite 'RegistryTests' failed at x\n\t Executed 1 test, with 1 failure (0 unexpected) in 1.0 (1.0) seconds\n")
            self.assertEqual(check["check_log"]({"log": str(log)}, ["RegistryTests"], 1), 1)
        self.assertEqual(work_differences.failures([(self.SUITES, 1, "\n".join(said))]), (set(), set(), {"RegistryTests/testARow"}))

    def test_a_run_that_judges_nothing_is_said_and_names_nothing_as_passing(self):
        lines = self.report([self.CHECKED], {"tools/conform": (3, "")})
        self.assertEqual(lines, [work_differences.UNJUDGED + "UIKit/UIView (tools/conform ended with status 3)"])
        lines = self.report([(self.SUITES, 1, self.NAMED)], {"tools/build": (3, "")})
        self.assertEqual(lines, [work_differences.UNJUDGED + "the failed tests (tools/build ended with status 3)"])

    def test_nothing_runs_without_a_work_build_or_a_failure_it_could_tell(self):
        self.assertEqual(self.report([self.CHECKED], {}, kind="full"), [])
        self.assertEqual(self.commands, [])
        self.assertEqual(self.report([("tools/lint-integrity", 1, "lint: x\n"), ("tools/conform --changed UIKit", 0, "")], {}), [])
        self.assertEqual(self.commands, [])


if __name__ == "__main__":
    unittest.main()
