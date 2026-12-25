#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The two kinds of build of the Nashi target (harness/build-kinds.md)."""
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import runpy
import sys
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "harness"))
import build_kind
import work_differences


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

    def test_work_is_unoptimized_and_full_is_optimized(self):
        self.assertEqual((build_kind.optimization("work"), build_kind.optimization("full")), ("-Onone", "-O"))


STAND_IN = """import os
def toolchain_dir():
    return os.environ["HOME_OF_TOOLCHAIN"]
def good_stdlib(build):
    good_compiler(build)
def good_clang(build):
    good_compiler(build)
def good_compiler(build):
    with open(os.path.join(build, "record")) as f:
        return "swiftc", {"sources": f.read()}
"""


class Effective(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / "toolchain").mkdir()
        (self.root / "toolchain/build").write_text(STAND_IN)
        patch = mock.patch.dict(os.environ, HOME_OF_TOOLCHAIN=self.tmp.name)
        patch.start()
        self.addCleanup(patch.stop)

    def record(self, directory, sources):
        (self.root / directory).mkdir(exist_ok=True)
        (self.root / directory / "record").write_text(sources)

    def work(self):
        return build_kind.effective(self.tmp.name, {"NASHI_BUILD_KIND": "work"})

    def test_work_is_made_when_both_compilers_come_from_the_same_sources(self):
        self.record("build", "one")
        self.record("build-noassert", "one")
        self.assertEqual(self.work(), ("work", None))

    def test_a_compiler_of_other_sources_gives_full_and_says_so(self):
        self.record("build", "two")
        self.record("build-noassert", "one")
        kind, why = self.work()
        self.assertEqual(kind, "full")
        self.assertIn("toolchain/build --without-assertions", why)

    def test_without_the_compiler_a_work_step_gets_full_and_the_reason(self):
        self.record("build", "one")
        kind, why = self.work()
        self.assertEqual(kind, "full")
        self.assertIn("no usable compiler without assertions", why)

    def test_a_run_that_asks_for_full_reads_no_compiler(self):
        self.assertEqual(build_kind.effective("/nowhere", {}), ("full", None))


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
    def test_the_modules_of_a_work_build_are_compiled_without_optimization(self):
        build = load(ROOT / "tools/build", "nashi_tools_build")
        flags = {"swiftc": "swiftc", "triple": "t", "swiftc_flags": [], "link_flags": []}
        for kind, wanted, other in (("work", "-Onone", "-O"), ("full", "-O", "-Onone")):
            build.KIND = kind
            command = build.swift_module("UIKit", ["a.swift"], "out", flags, 1, "log")
            self.assertIn(wanted, command)
            self.assertNotIn(other, command)


class Callers(unittest.TestCase):
    def test_only_a_work_step_asks_for_the_work_build(self):
        with mock.patch.dict(os.environ, NASHI_BUILD_KIND="work"):
            runner = runpy.run_path(str(ROOT / "harness/agent-run"))
            for role in ("planner", "spec-author", "probe-author", "reviewer"):
                self.assertEqual(runner["child_env"](role)["NASHI_BUILD_KIND"], "full", role)
        with mock.patch.dict(os.environ, NASHI_BUILD_KIND="full"):
            self.assertEqual(runner["child_env"]("implementer")["NASHI_BUILD_KIND"], "work")


class Differences(unittest.TestCase):
    CHECKED = ("tools/conform --changed UIKit", 1, "FAIL UIKit/UIView/one\nFAIL UIKit/UIView/two\nconform: 1/3 PASS\n")

    def report(self, results, answers, kind="work"):
        self.commands, self.restored = [], []

        def run(wt, command):
            self.commands.append(command)
            return answers[command.split()[0]]

        return work_differences.report("/wt", results, work=(kind, None), run=run, restore=lambda: self.restored.append(True))

    def test_a_probe_that_passes_in_a_work_build_is_named_and_one_that_fails_there_is_not(self):
        lines = self.report([self.CHECKED], {"tools/conform": (1, "FAIL UIKit/UIView/two\n")})
        self.assertEqual(lines, [work_differences.PREFIX + "UIKit/UIView/one"])
        self.assertEqual(self.commands, ["tools/conform --filter UIKit/UIView"])
        self.assertEqual(self.restored, [True])

    def test_a_python_test_that_passes_in_a_work_build_is_named(self):
        failed = ("tools/build --test", 1, "FAIL: test_a (test_m.C.test_a)\nERROR: test_b (test_m.C.test_b)\n")
        lines = self.report([failed], {"tools/build": (1, "test_a (test_m.C.test_a) ... ok\ntest_b (test_m.C.test_b) ... ERROR\n")})
        self.assertEqual(lines, [work_differences.PREFIX + "test_m.C.test_a"])
        self.assertEqual(self.commands, ["tools/build --test --only test_m.C.test_a,test_m.C.test_b"])

    def test_a_run_that_judges_nothing_is_said_and_names_nothing_as_passing(self):
        lines = self.report([self.CHECKED], {"tools/conform": (3, "")})
        self.assertEqual(lines, ["make check: not told apart by the kind of build: UIKit/UIView (tools/conform ended with status 3)"])

    def test_nothing_runs_without_a_work_build_or_a_failure_it_could_tell(self):
        self.assertEqual(self.report([self.CHECKED], {}, kind="full"), [])
        self.assertEqual(self.commands, [])
        self.assertEqual(self.report([("tools/lint-integrity", 1, "lint: x\n"), ("tools/conform --changed UIKit", 0, "")], {}), [])
        self.assertEqual(self.commands, [])


if __name__ == "__main__":
    unittest.main()
