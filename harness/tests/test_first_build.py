#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""A fresh worktree takes the build of main that a landing kept, and nothing else of it than a full
build would make (harness/first-build.md).

The cases of harness/first_build.py use made-up targets. Those of tools/build use the scratch tree
of test_build_units.py, committed, with a second worktree of it at another path.
"""
import ast
import concurrent.futures
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import resource
import shutil
import subprocess
import sys
import tempfile
import time
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
sys.path.append(str(ROOT / "harness" / "tests"))
sys.dont_write_bytecode = True

import build_units
import compiler_threads
import first_build
import relocation
import work_build
import work_cpu
import target_modules
from hang_limit import HANG_LIMIT
import test_build_units

NAMES = ("frameworks", "Unit")
OUT = ".build/nashi-target"


class Kept(unittest.TestCase):
    """A made-up target with a record for each of its two units, and a store."""

    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-first-build-")
        self.addCleanup(scratch.cleanup)
        self.scratch = Path(scratch.name).resolve()
        self.top, self.other = self.scratch / "landing", self.scratch / "item"
        self.store = str(self.scratch / "state" / "first-build")
        self.other.mkdir()
        self.target(self.top)

    def put(self, top, path, text):
        path = top / OUT / path
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def record(self, top, name, outputs):
        out = top / OUT
        found = {}
        for output in outputs:
            found.update(build_units.listing(str(out / output), str(top)))
        self.put(top, "records/%s.json" % name,
                 json.dumps({"version": 1, "inputs": "i", "read": {}, "outputs": found, "interface": "f"}))

    def target(self, top, word="one"):
        out = top / OUT
        self.put(top, "frameworks/lib/libBase.so", word)
        self.put(top, "frameworks/.nashi-frameworks", "made by build-frameworks")
        self.put(top, "frameworks/obj/port/libobjc.so.A", "port " + word)
        (out / "frameworks/lib/libobjc.so").symlink_to("../obj/port/libobjc.so.A")
        (out / "frameworks/lib/outside").symlink_to("/usr/lib")
        self.put(top, "frameworks/obj/other/unused.o", "unused")
        self.put(top, "frameworks/flags.json", json.dumps({"link_flags": ["-L", str(out / "frameworks/lib")]}))
        self.put(top, "Unit/include/Unit.swiftmodule", word)
        self.put(top, "Unit/include/Unit.swiftsourceinfo", str(top) + "/Sources/a.swift")
        self.put(top, "Unit/symbols/Unit.symbols.json", json.dumps({"uri": "file://%s/Sources/a.swift" % top}))
        self.record(top, "frameworks", ["frameworks/lib", "frameworks/flags.json"])
        self.record(top, "Unit", ["Unit/include", "Unit/symbols"])
        self.put(top, "records/unclaimed", "digest")
        self.put(top, "all-made", "")

    COMPILERS = None  # of the kind full

    def keep(self, top=None, since=0, toolchain="tools"):
        if self.COMPILERS:
            since = None
        first_build.keep(str(top or self.top), self.store, NAMES, toolchain, "c" * 40, since, self.COMPILERS)

    def restore(self, top=None, toolchain="tools"):
        return first_build.restore(str(top or self.other), self.store, toolchain, self.COMPILERS)

    def files(self, top):
        out = top / OUT
        return sorted(os.path.relpath(os.path.join(directory, name), out)
                      for directory, _, names in os.walk(out) for name in names)

    def assert_full_build(self, said, why, top=None):
        self.assertIn("a full build", said)
        self.assertIn(why, said)
        top = top or self.other
        self.assertFalse(os.path.lexists(top / OUT))
        self.assertFalse(os.path.lexists(str(top / OUT) + ".first"))

    def test_the_copy_is_whole_at_the_other_path_and_no_link_to_the_kept_build(self):
        self.keep()
        self.assertIn("copied the kept%s build of cccccccccc" % (" work" if self.COMPILERS else ""), self.restore())
        out = self.other / OUT
        self.assertEqual(json.loads((out / "frameworks/flags.json").read_text()), {"link_flags": ["-L", str(out / "frameworks/lib")]})
        self.assertIn(str(self.other), (out / "Unit/symbols/Unit.symbols.json").read_text())
        self.assertEqual(os.readlink(out / "frameworks/lib/libobjc.so"), "../obj/port/libobjc.so.A")
        self.assertEqual((out / "frameworks/lib/libobjc.so").read_text(), "port one")
        self.assertEqual(os.readlink(out / "frameworks/lib/outside"), "/usr/lib")
        # What no output names or links to stays behind, and so does the source information.
        self.assertFalse((out / "frameworks/obj/other").exists())
        self.assertFalse((out / "Unit/include/Unit.swiftsourceinfo").exists())
        self.assertFalse((out / "all-made").exists())
        # Without its marker a build script would refuse to make the directory again.
        self.assertTrue((out / "frameworks/.nashi-frameworks").is_file())
        kept = os.stat(Path(self.store) / "files/frameworks/lib/libBase.so")
        copied = os.stat(out / "frameworks/lib/libBase.so")
        self.assertNotEqual(kept.st_ino, copied.st_ino)
        self.assertEqual((kept.st_nlink, copied.st_nlink), (1, 1))
        for name in NAMES:
            record = build_units.read_record(str(out / "records"), name)
            self.assertTrue(build_units.whole(str(self.other), record), name)

    def test_nothing_of_a_probe_run_is_kept(self):
        for path in ("stage/conformance/probes/a.swift", "probes/lib/libProbeStage.so", "ProbeKit/bin/ProbeHost",
                     "frameworks/obj/module-cache/x.pcm"):
            self.put(self.top, path, "probe")
        self.keep()
        manifest = json.loads((Path(self.store) / "manifest.json").read_text())
        held = sorted(os.path.relpath(os.path.join(directory, name), self.store)
                      for directory, _, names in os.walk(self.store) for name in names)
        for name in list(manifest["files"]) + held:
            self.assertNotRegex(name, r"(^|/)(stage|probes|ProbeKit|conformance|module-cache)(/|$)")

    def test_a_record_that_names_an_output_of_a_probe_run_keeps_nothing(self):
        self.put(self.top, "probes/lib/libProbeStage.so", "probe")
        self.record(self.top, "Unit", ["Unit/include", "probes/lib"])
        with self.assertRaisesRegex(first_build.Unusable, "is no file of a unit"):
            self.keep()
        self.assertFalse(os.path.lexists(self.store))

    def test_a_target_the_landing_did_not_make_is_not_kept(self):
        (self.top / OUT / "all-made").unlink()
        with self.assertRaisesRegex(first_build.Unusable, "not a whole build of everything"):
            self.keep()
        self.put(self.top, "all-made", "")
        with self.assertRaisesRegex(first_build.Unusable, "made before this landing"):
            self.keep(since=float("inf"))
        (self.top / OUT / "Unit/include/Unit.swiftmodule").write_text("cut")
        with self.assertRaisesRegex(first_build.Unusable, "not a whole build"):
            self.keep()
        self.assertFalse(os.path.lexists(self.store))

    def test_an_output_that_holds_the_path_keeps_nothing_and_leaves_the_earlier_build(self):
        self.keep()
        self.put(self.top, "frameworks/lib/libBase.so", "rpath " + str(self.top))
        self.record(self.top, "frameworks", ["frameworks/lib", "frameworks/flags.json"])
        with self.assertRaisesRegex(first_build.Unusable, "holds the worktree's path"):
            self.keep()
        self.assertEqual((Path(self.store) / "files/frameworks/lib/libBase.so").read_text(), "one")
        base = os.path.basename(self.store)
        self.assertEqual(sorted(os.listdir(Path(self.store).parent)), [base, base + ".lock"])

    def test_an_absolute_link_into_the_worktree_keeps_nothing(self):
        link = self.top / OUT / "frameworks/lib/libobjc.so"
        link.unlink()
        link.symlink_to(self.top / OUT / "frameworks/obj/port/libobjc.so.A")
        self.record(self.top, "frameworks", ["frameworks/lib", "frameworks/flags.json"])
        with self.assertRaisesRegex(first_build.Unusable, "only holds there"):
            self.keep()

    def test_the_next_build_replaces_the_kept_one_and_clears_what_a_stopped_run_left(self):
        self.keep()
        leftover = Path(self.store + ".new")
        leftover.mkdir()
        self.target(self.scratch / "second", "two")
        self.keep(self.scratch / "second")
        self.assertFalse(leftover.exists())
        self.restore()
        self.assertEqual((self.other / OUT / "frameworks/lib/libBase.so").read_text(), "two")

    def test_no_kept_build_is_a_full_build(self):
        self.assert_full_build(self.restore(), "no build is kept")

    def test_a_kept_build_with_a_missing_file_is_a_full_build(self):
        self.keep()
        (Path(self.store) / "files/Unit/include/Unit.swiftmodule").unlink()
        self.assert_full_build(self.restore(), "Unit.swiftmodule")

    def test_a_kept_file_that_is_not_the_one_named_is_a_full_build(self):
        self.keep()
        (Path(self.store) / "files/frameworks/lib/libBase.so").write_text("cut")
        self.assert_full_build(self.restore(), "not the file the manifest names")

    def test_another_toolchain_is_a_full_build(self):
        self.keep()
        self.assert_full_build(self.restore(toolchain="newer"), "another toolchain")

    def test_a_manifest_that_is_missing_or_malformed_or_names_a_path_outside_is_a_full_build(self):
        self.keep()
        manifest = Path(self.store) / "manifest.json"
        saved = json.loads(manifest.read_text())
        manifest.unlink()
        self.assert_full_build(self.restore(), "manifest.json")
        manifest.write_text("{")
        self.assert_full_build(self.restore(), "cannot be read")
        for path in ("../escaped", "/escaped", "stage/a.swift"):
            manifest.write_text(json.dumps(dict(saved, files={path: {"dir": True}})))
            self.assert_full_build(self.restore(), "is no file of a unit")
        manifest.write_text(json.dumps(dict(saved, version=3)))
        self.assert_full_build(self.restore(), "version %d" % saved["version"])

    def test_nothing_is_written_through_a_link_of_the_kept_build(self):
        self.keep()
        manifest = Path(self.store) / "manifest.json"
        saved = json.loads(manifest.read_text())
        away = self.scratch / "away"
        away.mkdir()
        files = {"a": {"link": str(away)}, "a/b": {"dir": True}}
        manifest.write_text(json.dumps(dict(saved, files=files)))
        self.assert_full_build(self.restore(), "through a link")
        self.assertEqual(os.listdir(away), [])

    def test_a_copy_that_was_stopped_is_started_again(self):
        self.keep()
        half = self.other / (OUT + ".first") / "half"
        half.parent.mkdir(parents=True)
        half.write_text("half")
        self.assertIn("copied", self.restore())
        self.assertFalse((self.other / OUT / "half").exists())

    def test_a_worktree_with_a_target_is_left_alone(self):
        self.keep()
        self.put(self.other, "mine", "mine")
        self.assertIsNone(self.restore())
        self.assertEqual(self.files(self.other), ["mine"])

    def test_a_fresh_worktree_that_holds_only_a_stage_of_probes_gets_the_kept_build(self):
        self.keep()
        self.put(self.other, "stage/conformance/probes/a.swift", "staged")
        self.assertIn("copied", self.restore())
        self.assertEqual((self.other / OUT / "stage/conformance/probes/a.swift").read_text(), "staged")
        self.assertEqual((self.other / OUT / "frameworks/lib/libBase.so").read_text(), "one")
        self.assertTrue((self.other / OUT / "records/frameworks.json").is_file())
        self.assertFalse(os.path.lexists(str(self.other / OUT) + ".first"))

    def test_a_failed_copy_leaves_the_stage_alone(self):
        self.put(self.other, "stage/a.swift", "staged")
        said = self.restore()
        self.assertIn("a full build", said)
        self.assertEqual(self.files(self.other), ["stage/a.swift"])

    def test_two_items_that_start_at_once_each_get_the_whole_build(self):
        self.keep()
        items = [self.scratch / name for name in ("a", "b")]
        for item in items:
            item.mkdir()
        with concurrent.futures.ThreadPoolExecutor(2) as pool:
            said = list(pool.map(self.restore, items))
        for item, line in zip(items, said):
            self.assertIn("copied", line)
        self.assertEqual(self.files(items[0]), self.files(items[1]))
        self.assertIn("Unit/include/Unit.swiftmodule", self.files(items[0]))

    def test_a_landing_that_replaces_the_kept_build_during_a_copy_leaves_a_full_build(self):
        self.keep()
        self.target(self.scratch / "second", "two")
        read, replaced = first_build.read_bytes, []

        def read_then_replace(path):
            data = read(path)
            if not replaced and path.startswith(self.store) and not path.endswith("manifest.json"):
                replaced.append(path)
                self.keep(self.scratch / "second")
            return data

        with mock.patch.object(first_build, "read_bytes", read_then_replace):
            said = self.restore()
        self.assertEqual(len(replaced), 1)
        self.assert_full_build(said, "the kept build was replaced")


class KeptWork(Kept):
    """The kept build of kind work, beside the one of kind full (harness/first-build.md). The cases of
    Kept run here too, with the store and the manifest of kind work."""

    COMPILERS = {"full": "with assertions", "work": "without"}

    def setUp(self):
        super().setUp()
        self.store = str(self.scratch / "state" / "first-build-work")

    def test_a_target_the_landing_did_not_make_is_not_kept(self):
        """A work build is made in a checkout that keeps its units: it needs no all-made and no unit
        made since a time, but every unit whole."""
        (self.top / OUT / "all-made").unlink()
        self.keep()
        shutil.rmtree(self.store)
        (self.top / OUT / "Unit/include/Unit.swiftmodule").write_text("cut")
        with self.assertRaisesRegex(first_build.Unusable, "not a whole build"):
            self.keep()
        self.assertFalse(os.path.lexists(self.store))


class Kinds(unittest.TestCase):
    COMPILERS = KeptWork.COMPILERS

    def setUp(self):
        self.made = Kept("test_no_kept_build_is_a_full_build")
        self.made.setUp()
        self.addCleanup(self.made.doCleanups)
        self.top, self.other = str(self.made.top), self.made.other
        self.full = self.made.store
        self.work = self.full + "-work"

    def keep_work(self):
        first_build.keep(self.top, self.work, NAMES, "tools", "d" * 40, compilers=self.COMPILERS)

    def test_the_manifest_of_a_work_build_names_its_kind_and_both_compilers(self):
        self.keep_work()
        manifest = json.loads((Path(self.work) / "manifest.json").read_text())
        self.assertEqual((manifest["version"], manifest["kind"], manifest["compilers"]), (2, "work", self.COMPILERS))
        said = first_build.restore(str(self.other), self.work, "tools", self.COMPILERS)
        self.assertIn("copied the kept work build of dddddddddd", said)

    def test_a_kind_is_never_given_the_other_s_build(self):
        self.made.keep()
        self.keep_work()
        for store, compilers, why in ((self.work, None, "version 1"), (self.full, self.COMPILERS, "version 2")):
            said = first_build.restore(str(self.other), store, "tools", compilers)
            self.assertIn("a full build", said)
            self.assertIn(why, said)
            self.assertFalse(os.path.lexists(self.other / OUT))

    def test_another_compiler_of_either_kind_copies_nothing(self):
        self.keep_work()
        for kind in ("full", "work"):
            said = first_build.restore(str(self.other), self.work, "tools", dict(self.COMPILERS, **{kind: "newer"}))
            self.assertIn("another toolchain", said)
            self.assertFalse(os.path.lexists(self.other / OUT))

    def test_the_marker_of_a_tree_s_kind_is_no_build(self):
        self.made.keep()
        (self.other / OUT).mkdir(parents=True)
        (self.other / OUT / "kind").write_text("full")
        self.assertIn("copied", first_build.restore(str(self.other), self.full, "tools"))
        self.assertEqual((self.other / OUT / "kind").read_text(), "full")


class WorkBuildSchedule(unittest.TestCase):
    """When the dispatcher's side makes the kept work build (harness/work_build.py)."""

    def held(self, memory):
        return work_build.WorkBuild("/nowhere", "/nowhere", memory, None, None)

    def test_the_newest_tip_is_due_once_and_the_day_s_making_is_due_again(self):
        self.assertTrue(self.held({}).due("a", 100))
        held = self.held({"work_build": {"tip": "a", "at": 100}})
        self.assertFalse(held.due("a", 100 + 86399))
        self.assertTrue(held.due("b", 101))
        self.assertTrue(held.due("a", 100 + 86400))
        self.assertTrue(held.due("a", 99))


class WorkBuildAnswers(unittest.TestCase):
    """What the dispatcher's side records of a build that ended."""

    def test_the_planner_is_told_once_of_a_build_not_kept_and_again_after_one_was(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-work-answer-")
        self.addCleanup(scratch.cleanup)
        memory, told, reported = {}, [], []
        held = work_build.WorkBuild(scratch.name, scratch.name, memory, lambda name, **more: reported.append((name, more)), told.append)

        def ended(**answer):
            Path(held.output).write_text("noise\n%s\n" % json.dumps(answer))
            held.child, held.tip = mock.Mock(returncode=0), "a"
            held.ended(5)

        for _ in range(2):
            ended(kept=False, reason="holds the path")
        self.assertEqual(len(told), 1)
        self.assertIn("holds the path", told[0])
        ended(kept=True)
        ended(kept=False, reason="holds the path")
        self.assertEqual(len(told), 2)
        ended(kept=False, busy=True)
        self.assertEqual((len(reported), memory["work_build"]), (4, {"tip": "a", "at": 5}))


class Relocatable(unittest.TestCase):
    def test_search_paths_below_the_worktree_are_written_from_the_output(self):
        command = ["swiftc", "-resource-dir", "/w/.build/t/frameworks/lib/swift",
                   "-Xlinker", "-rpath", "-Xlinker", "/w/.build/t/A/lib", "-Xlinker", "-rpath", "-Xlinker", "/usr/lib/x",
                   "-Xlinker", "-rpath", "-Xlinker", "$ORIGIN",
                   "-o", "/w/.build/t/B/lib/libB.so"]
        # The tool runs in the worktree, so that a relative name would look like one below it.
        with mock.patch("os.getcwd", return_value="/w"):
            made = relocation.relocatable(command, command[-1], "/w")
        self.assertEqual([made[i + 3] for i in range(len(made) - 3) if made[i:i + 3] == ["-Xlinker", "-rpath", "-Xlinker"]],
                         ["$ORIGIN/../../frameworks/lib/swift/nashi", "$ORIGIN/../../A/lib", "/usr/lib/x", "$ORIGIN"])
        self.assertIn("-no-toolchain-stdlib-rpath", made)

    def test_a_resource_directory_outside_the_worktree_keeps_the_compilers_own_search_path(self):
        command = ["swiftc", "-resource-dir", "/toolchain/lib/swift", "-o", "/w/libB.so"]
        self.assertEqual(relocation.relocatable(command, "/w/libB.so", "/w"), command)

    def test_sources_of_the_worktree_are_named_from_it(self):
        command = ["swiftc", "/w/Sources/A/a.swift", "/elsewhere/b.swift", "-o", "/w/libB.so"]
        self.assertEqual(relocation.relocatable(command, "/w/libB.so", "/w")[1:3], ["Sources/A/a.swift", "/elsewhere/b.swift"])

    def test_the_records_digest_does_not_see_where_the_worktree_is(self):
        # A unit's command can be a tuple, and can hold lists of flags.
        inputs = {"command": ("swiftc", "-I/r/.worktrees/a/x", "/r/.worktrees/a_b/y", "/r/.worktrees/a")}
        self.assertEqual(build_units.placeless(inputs, "/r/.worktrees/a"),
                         {"command": ["swiftc", "-I<worktree>/x", "/r/.worktrees/a_b/y", "<worktree>"]})


class FirstBuildOfTheTool(unittest.TestCase):
    """tools/build of the scratch tree: the landing at one path, the items at others."""

    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-first-build-tool-")
        cls.addClassCleanup(scratch.cleanup)
        cls.scratch = Path(scratch.name).resolve()
        cls.landing = cls.scratch / "landing"
        test_build_units.ReuseTests.make_tree(cls.landing)
        (cls.landing / ".gitignore").write_text(".build/\nharness/state/\n__pycache__/\n")
        # The compiler writes the length of a source's name into this check.
        with open(cls.landing / "Sources/SwiftUI/A.swift", "a") as f:
            f.write("public func escaping(_ body: () -> Void) { withoutActuallyEscaping(body) { each in each() } }\n")
        cls.git("config", "user.name", "Test")
        cls.git("config", "user.email", "test@example.invalid")
        cls.git("add", ".")
        cls.git("commit", "-qm", "fixture")
        began = time.time()
        cls.built(cls.landing)
        done = subprocess.run([sys.executable, "-B", "tools/build", "--keep-first-build", str(began - 1)], cwd=cls.landing,
                              env=dict(os.environ, NASHI_EVERY_UNIT=""), capture_output=True, text=True, timeout=HANG_LIMIT)
        if done.returncode != 0:
            raise AssertionError(done.stdout + done.stderr)

    @classmethod
    def git(cls, *args):
        subprocess.run(["git", *args], cwd=cls.landing, check=True, capture_output=True, timeout=HANG_LIMIT)

    @classmethod
    def built(cls, tree, every=""):
        """(the units made, the lines of the log) of a build."""
        done = test_build_units.ReuseTests.run_build(tree, every)
        if done.returncode != 0:
            raise AssertionError(done.stdout + done.stderr)
        report = json.loads(done.stdout)
        if report["interface_differences"]:
            raise AssertionError(report["interface_differences"])
        lines = Path(report["log"]).read_text().splitlines()
        return [line.split()[2].rstrip(":") for line in lines if line.startswith("tools/build: unit ") and " made in " in line], lines

    def item(self, name):
        tree = self.scratch / name
        self.git("worktree", "add", "-q", "--detach", str(tree))
        self.addCleanup(self.git, "worktree", "remove", "--force", str(tree))
        return tree

    def program(self, tree):
        return subprocess.run([str(tree / OUT / "bin/nashi")], capture_output=True, text=True, check=True,
                              timeout=HANG_LIMIT).stdout

    def change(self, tree, path, old, new):
        text = (tree / path).read_text()
        self.assertEqual(text.count(old), 1, path)
        (tree / path).write_text(text.replace(old, new))

    def test_an_unchanged_item_makes_nothing_and_runs_without_the_landing_s_target(self):
        tree = self.item("unchanged-item-with-a-longer-name")
        made, lines = self.built(tree)
        self.assertEqual(made, [])
        self.assertTrue(any("copied the kept build" in line for line in lines), lines)
        away = self.scratch / "away"
        (self.landing / OUT).rename(away)
        self.addCleanup(away.rename, self.landing / OUT)
        self.assertEqual(self.program(tree), "1230 5 6\n")

    def test_an_item_whose_probes_are_staged_before_its_first_build_makes_nothing(self):
        tree = self.item("staged")
        stage = tree / OUT / "stage"
        stage.mkdir(parents=True)
        (stage / "Probe.swift").write_text("// staged\n")
        made, lines = self.built(tree)
        self.assertEqual(made, [])
        self.assertTrue(any("copied the kept build" in line for line in lines), lines)
        self.assertTrue((stage / "Probe.swift").is_file())
        self.assertEqual(self.program(tree), "1230 5 6\n")

    def test_a_changed_item_behaves_as_after_a_full_build(self):
        for name, path, old, new, units, output in (
                ("swiftui", "Sources/SwiftUI/A.swift", '"\\(uiBody())', '"b\\(uiBody())', ["SwiftUI"], "b1230 5 6\n"),
                ("base", "Sources/ObjCRuntime/Base.swift", "Int { 1 }", "Int { 7 }", ["frameworks.base"], "7230 5 6\n")):
            tree = self.item(name)
            self.change(tree, path, old, new)
            made, _ = self.built(tree)
            self.assertEqual([unit for unit in made if unit != "nashi"], units, name)
            self.assertEqual(self.program(tree), output)
            self.assertGreater(len(self.built(tree, "force")[0]), 5)
            self.assertEqual(self.program(tree), output)

    def test_the_checks_and_the_nightly_do_not_read_the_kept_build(self):
        tree = self.item("check")
        made, lines = self.built(tree, "1")
        self.assertLessEqual(set(test_build_units.FRAMEWORK_UNITS), set(made))
        self.assertFalse(any("kept build" in line for line in lines))

    def content(self, path):
        """The bytes of an output; of a linked image without what two compiles at one path differ in
        too: the symbol table, which names the compiler's temporary objects, and the module hash. The
        suffix module's library is compiled in each build and keeps the module hash alone of these."""
        data = path.read_bytes()
        if path.name == "libNashiPublicSuffixes.a":
            strip = ["-D"]
        elif data.startswith(b"\x7fELF"):
            strip = ["--strip-all", "--remove-section=.note.gnu.build-id"]
        else:
            return data
        made = self.scratch / "stripped"
        subprocess.run(["objcopy", *strip, "--remove-section=.swift_modhash", str(path), str(made)],
                       check=True, capture_output=True, timeout=HANG_LIMIT)
        return made.read_bytes()

    def test_two_builds_of_one_tree_at_two_paths_make_the_same_outputs(self):
        """What a unit's output says of where it was made is only in the text files written anew."""
        tree = self.item("another-path")
        self.built(tree, "1")
        compared = 0
        later = [name for name in target_modules.TARGET_UNITS if name != "frameworks"]
        for name in [*test_build_units.FRAMEWORK_UNITS, *later]:
            record = self.landing / OUT / "records" / (name + ".json")
            here = json.loads(record.read_text())["outputs"]
            there = json.loads((tree / OUT / "records" / record.name).read_text())["outputs"]
            self.assertEqual(sorted(here), sorted(there), record.name)
            for path in here:
                first, second = self.landing / path, tree / path
                if path.endswith(first_build.LEFT_OUT) or first.is_symlink():
                    continue
                data, other = self.content(first), self.content(second)
                if first_build.rewritten(path[len(OUT) + 1:]):
                    other = other.replace(os.fsencode(tree), os.fsencode(self.landing))
                else:
                    self.assertNotIn(os.fsencode(tree), second.read_bytes(), path)
                self.assertTrue(data == other, path)
                compared += 1
        self.assertGreater(compared, 15)


# What the real steps of the frameworks read, below the worktree.
REAL = ("Sources/ObjCRuntime/build-frameworks", "Sources/ObjCRuntime/HostPlugins", "harness/aac_library.py", "harness/relocation.py", "harness/compiler_threads.py",
        "tools/build-harfbuzz", "toolchain/SWIFT_VERSION", "ThirdParty/objc4", "ThirdParty/harfbuzz",
        "ThirdParty/swift-foundation/Sources/FoundationMacros", "ThirdParty/icu/LocaleData")
C_SOURCE = """// SPDX-License-Identifier: Apache-2.0
const char *where(void) { return __FILE__; }
"""
SWIFT_SOURCE = """// SPDX-License-Identifier: Apache-2.0
public func escaping(_ body: () -> Void) { withoutActuallyEscaping(body) { each in each() } }
"""


class RealStepsAtTwoPaths(unittest.TestCase):
    """The real steps of the frameworks unit, run on the real sources where they are small enough
    and through the real run() of build-frameworks otherwise, in two worktrees whose paths differ
    in length."""

    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-first-build-real-")
        cls.addClassCleanup(scratch.cleanup)
        cls.scratch = Path(scratch.name).resolve()
        cls.roots = [cls.scratch / "one", cls.scratch / "another-path-that-is-longer"]
        cls.official = subprocess.run(["bash", "-c", ". harness/env.sh && command -v swiftc"], cwd=ROOT, check=True,
                                      capture_output=True, text=True, timeout=HANG_LIMIT).stdout.strip()
        cls.swiftc = test_build_units.nashi_swiftc()
        for number, root in enumerate(cls.roots):
            for name in REAL:
                (root / name).parent.mkdir(parents=True, exist_ok=True)
                if (ROOT / name).is_dir():
                    shutil.copytree(ROOT / name, root / name, symlinks=True)
                else:
                    shutil.copy2(ROOT / name, root / name)
            (root / "Sources/where.c").write_text(C_SOURCE)
            (root / "Sources/escaping.swift").write_text(SWIFT_SOURCE)
        # A hit of ccache from the first worktree would hide what the second one writes.
        with mock.patch.dict(os.environ, CCACHE_DISABLE="1"):
            steps = [cls.load(root, number) for number, root in enumerate(cls.roots)]
        with concurrent.futures.ThreadPoolExecutor(2) as pool:
            list(pool.map(cls.make, cls.roots, steps))

    @classmethod
    def load(cls, root, number):
        path = str(root / "Sources/ObjCRuntime/build-frameworks")
        loader = importlib.machinery.SourceFileLoader("build_frameworks_at_%d" % number, path)
        module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        loader.exec_module(module)
        return module

    @classmethod
    def make(cls, root, steps):
        out = root / ".build/out"
        for name in ("include", "lib", "obj"):
            (out / name).mkdir(parents=True)
        clang = os.path.join(os.path.dirname(cls.swiftc), "clang")
        machine = os.uname().machine
        triple = machine + "-nashi-linux-gnu"
        threads = len(os.sched_getaffinity(0))
        subprocess.run([sys.executable, "-B", str(root / "tools/build-harfbuzz")], check=True, capture_output=True,
                       timeout=HANG_LIMIT)
        steps.build_objc4(str(out), clang, machine, threads, HANG_LIMIT)
        steps.stage_host_plugins(str(out), cls.official, HANG_LIMIT)

        def assemble(source, target, *extra):
            return [clang, "--no-default-config", "-target", triple, "-fPIC", "-O2", "-Wall", "-Werror", *extra,
                    "-c", source, "-o", target]

        steps.build_apple_icu_data(str(root / "ThirdParty"), str(out / "obj"), assemble,
                                   str(out / "obj/Foundation-AppleICUResources.o"), HANG_LIMIT)
        steps.run([clang, "--no-default-config", "-target", triple, "-fPIC", "-O2", "-g", "-c", str(root / "Sources/where.c"),
                   "-o", str(out / "obj/where.o")], HANG_LIMIT)

        def swift(module, library):
            steps.run([cls.swiftc, "-target", triple, *steps.swift_resources(str(out), cls.official), "-module-name", module,
                       "-parse-as-library", "-O", "-enable-library-evolution", "-emit-module", "-emit-module-path",
                       str(out / "include" / (module + ".swiftmodule")), "-emit-library", "-L", str(out / "lib"),
                       "-Xlinker", "-rpath", "-Xlinker", str(out / "lib"), "-Xlinker", "-soname", "-Xlinker",
                       "lib%s.so" % module, str(root / "Sources/escaping.swift"), "-o", str(library)], HANG_LIMIT)

        swift("Plain", out / "lib/libPlain.so")
        # A value type is built apart and moved into the output directory.
        apart = out / "obj/value-types-build/lib"
        apart.mkdir(parents=True)
        swift("Value", apart / "libValue.so")
        (apart / "libValue.so").rename(out / "lib/libValue.so")

    def outputs(self, root):
        """{path below the output directory: (what a link points at, or None, and the file's bytes)}."""
        out = root / ".build/out"
        found = {}
        for directory, names, files in os.walk(out):
            names[:] = [name for name in names if name not in ("module-cache", "value-types-build")]
            for name in names + files:
                path = Path(directory) / name
                key = str(path.relative_to(out))
                if path.is_symlink():
                    found[key] = (os.readlink(path), b"")
                elif path.is_file() and not name.endswith(first_build.LEFT_OUT):
                    found[key] = (None, path.read_bytes())
        archive = root / ".build/harfbuzz-private/libnashi-harfbuzz.a"
        found["harfbuzz"] = (None, archive.read_bytes())
        return found

    def stripped(self, data):
        """A linked image without what two compiles at one path differ in too."""
        if not (data.startswith(b"\x7fELF") and data[16] in (2, 3)):
            return data
        whole, made = self.scratch / "whole", self.scratch / "stripped"
        whole.write_bytes(data)
        subprocess.run(["objcopy", "--strip-all", "--remove-section=.swift_modhash", "--remove-section=.note.gnu.build-id",
                        str(whole), str(made)], check=True, capture_output=True, timeout=HANG_LIMIT)
        return made.read_bytes()

    def test_the_steps_of_the_frameworks_make_the_same_at_two_paths(self):
        first, second = (self.outputs(root) for root in self.roots)
        self.assertEqual(sorted(first), sorted(second))
        for name in ("lib/libPlain.so", "lib/libValue.so", "include/Plain.swiftmodule", "obj/where.o", "harfbuzz",
                     "obj/objc4/lib/libobjc.so.A", "obj/objc4/lib/objcrt.o", "host-plugins/libNashiSwiftUIMacros.so",
                     "obj/apple-icu/data.S", "obj/Foundation-AppleICUResources.o",
                     "lib/swift/nashi/libobjc.so"):
            self.assertIn(name, first)
        for root, outputs in zip(self.roots, (first, second)):
            for name, (link, data) in outputs.items():
                self.assertNotIn(os.fsencode(root), data, name)
                self.assertNotIn(str(root), link or "", name)
        for name in first:
            self.assertEqual(first[name][0], second[name][0], name)
            self.assertTrue(self.stripped(first[name][1]) == self.stripped(second[name][1]), name)
        # The search path of a library built apart is written from where it ends up.
        self.assertIn(b"$ORIGIN/swift/nashi", first["lib/libValue.so"][1])


class TakenByACheck(unittest.TestCase):
    """The check of a landing takes the kept full build in place of making every unit, when nothing
    the target's build reads is other than what it was made from (harness/first-build.md)."""

    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-taken-build-")
        cls.addClassCleanup(scratch.cleanup)
        cls.scratch = Path(scratch.name).resolve()
        cls.landing = cls.scratch / "landing"
        test_build_units.ReuseTests.make_tree(cls.landing)
        (cls.landing / ".gitignore").write_text(".build/\nharness/state/\n__pycache__/\n")
        for args in (["config", "user.name", "Test"], ["config", "user.email", "test@example.invalid"],
                     ["add", "."], ["commit", "-qm", "fixture"]):
            cls.git(*args)
        cls.commit = cls.git("rev-parse", "HEAD").strip()
        cls.began = time.time()
        cls.made, _ = cls.check(cls.landing, take=False)
        cls.keep(cls.landing)
        cls.store = cls.landing / first_build.STORE
        cls.saved = cls.scratch / "saved"
        shutil.copytree(cls.store, cls.saved, symlinks=True)

    @classmethod
    def git(cls, *args):
        return subprocess.run(["git", *args], cwd=cls.landing, check=True, capture_output=True, text=True,
                              timeout=HANG_LIMIT).stdout

    @classmethod
    def keep(cls, tree):
        done = subprocess.run([sys.executable, "-B", "tools/build", "--keep-first-build", str(cls.began - 1)], cwd=tree,
                              env=dict(os.environ, NASHI_EVERY_UNIT=""), capture_output=True, text=True, timeout=HANG_LIMIT)
        if done.returncode != 0:
            raise AssertionError(done.stdout + done.stderr)

    @classmethod
    def check(cls, tree, take=True, every="1", step=("--build-tests",), **environment):
        """A build as a check runs it, of a landing when `take`: (the units made, what it said).
        `step` is empty for the builds that follow the check's build step."""
        env = dict(os.environ, NASHI_EVERY_UNIT=every, NASHI_KEPT_BUILD=str(tree) if take else "", **environment)
        done = subprocess.run([sys.executable, "-B", "tools/build", *step, "--json"], cwd=tree, env=env, capture_output=True,
                              text=True, timeout=HANG_LIMIT)
        if done.returncode != 0:
            raise AssertionError(done.stdout + done.stderr)
        report = json.loads(done.stdout)
        lines = Path(report["log"]).read_text().splitlines()
        made = [line.split()[2].rstrip(":") for line in lines if line.startswith("tools/build: unit ") and " made in " in line]
        return made, done.stderr + "\n".join(lines)

    def item(self, name):
        tree = self.scratch / name
        self.git("worktree", "add", "-q", "--detach", str(tree))
        self.addCleanup(self.git, "worktree", "remove", "--force", str(tree))
        return tree

    def setUp(self):
        shutil.rmtree(self.store)
        shutil.copytree(self.saved, self.store, symlinks=True)

    def program(self, tree):
        return subprocess.run([str(tree / OUT / "bin/nashi")], capture_output=True, text=True, check=True,
                              timeout=HANG_LIMIT).stdout

    def assert_made(self, tree, why, **how):
        made, said = self.check(tree, **how)
        self.assertEqual(made, self.made)
        self.assertNotIn("took the kept build", said)
        if why:
            self.assertIn("the kept build is not taken: " + why, said)
        self.assertEqual(self.program(tree), "1230 5 6\n")

    def test_a_harness_item_takes_the_build_and_its_program_answers_as_that_of_a_made_one(self):
        tree = self.item("harness-item")
        (tree / "harness/private_text.py").write_text("# SPDX-License-Identifier: Apache-2.0\n")
        made, said = self.check(tree)
        self.assertEqual(made, [])
        self.assertIn("tools/build: took the kept build of %s;" % self.commit, said)
        self.assertEqual(self.program(tree), self.program(self.landing))
        self.assertEqual(self.program(tree), "1230 5 6\n")
        # The builds of the check that follow, of the probes among them, make nothing and judge
        # nothing anew: what would refuse the build now comes after the check's build step.
        self.assertEqual(self.check(tree, step=(), SOURCE_DATE_EPOCH="1")[0], [])
        # A build that was taken is never kept as a new one.
        done = subprocess.run([sys.executable, "-B", "tools/build", "--keep-first-build", "0"], cwd=tree,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 3, done.stdout + done.stderr)
        self.assertIn("the build was taken", done.stdout)
        self.assertEqual((self.store / "made.json").read_bytes(), (self.saved / "made.json").read_bytes())
        # The build step of a later check judges again, and says that it runs on a taken build.
        made, said = self.check(tree)
        self.assertEqual(made, [])
        self.assertIn("tools/build: took the kept build of %s;" % self.commit, said.splitlines()[0])
        self.assertEqual(self.check(tree, SOURCE_DATE_EPOCH="1")[0], self.made)
        # Without its flags.json the target is not whole, so that the kept build is taken once more.
        (tree / OUT / "flags.json").unlink()
        self.assertIn("took the kept build", self.check(tree)[1])
        # A check that may take nothing, as the nightly's, makes everything anew.
        self.assertEqual(self.check(tree, take=False)[0], self.made)

    def test_a_tree_with_a_build_of_its_own_takes_the_kept_one_whole(self):
        tree = self.item("worked")
        self.check(tree, take=False, every="")
        with open(tree / "Sources/SwiftUI/Extra.swift", "a") as f:
            f.write("func later() {}\n")
        self.assertEqual(self.check(tree, take=False, every="")[0], ["SwiftUI", "nashi"])
        shutil.copy2(self.landing / "Sources/SwiftUI/Extra.swift", tree / "Sources/SwiftUI/Extra.swift")
        made, said = self.check(tree)
        self.assertEqual(made, [])
        self.assertIn("took the kept build", said)
        self.assertEqual(self.program(tree), "1230 5 6\n")
        # A check's later builds take nothing themselves.
        self.assertNotIn("took the kept build", self.check(self.item("no-step"), step=())[1])

    def test_a_file_no_rule_knows_and_another_environment_make_every_unit(self):
        tree = self.item("unknown-file")
        (tree / "ThirdParty/unknown").mkdir()
        (tree / "ThirdParty/unknown/new").write_text("x")
        self.assert_made(tree, "it was made from other files")
        self.assert_made(self.item("environment"), "it was made from other environment", SOURCE_DATE_EPOCH="1")

    def test_a_damaged_kept_build_makes_every_unit(self):
        kept = self.store / "files/frameworks/lib/libBase.so"
        data = kept.read_bytes()
        kept.write_bytes(data[:-1] + bytes([data[-1] ^ 1]))
        self.assert_made(self.item("damaged-file"), "frameworks/lib/libBase.so is not the file")

    def test_the_kept_work_build_is_never_read(self):
        work = self.landing / first_build.WORK_STORE
        shutil.copytree(self.store, work, symlinks=True)
        self.addCleanup(shutil.rmtree, work)
        shutil.rmtree(self.store)
        self.assert_made(self.item("work-only"), "[Errno 2]")
        shutil.copytree(self.saved, self.store, symlinks=True)

    def test_every_unit_forced_and_a_worktree_the_landing_does_not_name_take_nothing(self):
        self.assert_made(self.item("forced"), None, every="force")
        self.assert_made(self.item("unnamed"), None, take=False)


class TakenCopy(unittest.TestCase):
    """first_build.take on the made-up target of Kept."""

    INPUTS = {"files": "a"}

    def setUp(self):
        self.made = Kept("test_no_kept_build_is_a_full_build")
        self.made.setUp()
        self.addCleanup(self.made.doCleanups)
        self.made.put(self.made.top, "made-from.json", json.dumps({"version": 1, "from": self.INPUTS, "at": 100}))
        self.made.keep()
        self.store = Path(self.made.store)
        self.made.put(self.made.other, "mine", "mine")

    def take(self, now=200):
        return first_build.take(str(self.made.other), str(self.store), "tools", self.INPUTS, now)

    def assert_refused(self, why, **how):
        with self.assertRaisesRegex((first_build.Unusable, OSError), why):
            self.take(**how)
        self.assertEqual(self.made.files(self.made.other), ["mine"])
        self.assertFalse(os.path.lexists(str(self.made.other / OUT) + ".first"))

    def test_the_copy_replaces_what_the_target_held(self):
        commit, record = self.take()
        self.assertEqual((commit, record), ("c" * 40, {"version": 1, "from": self.INPUTS, "at": 100}))
        self.assertNotIn("mine", self.made.files(self.made.other))
        self.assertIn("frameworks/lib/libBase.so", self.made.files(self.made.other))

    def test_a_damaged_kept_build_is_refused_and_the_target_left(self):
        saved = self.scratch_copy()
        for damage, why in ((lambda: (self.store / "made.json").write_text("{"), "cannot be read"),
                            (lambda: (self.store / "made.json").write_text('{"version": 1}'), "not a record of version 1"),
                            (lambda: (self.store / "made.json").unlink(), "made.json"),
                            (lambda: (self.store / "manifest.json").write_bytes((self.store / "manifest.json").read_bytes() + b" "), "that of another build"),
                            (lambda: (self.store / "files/frameworks/lib/libBase.so").write_text("cut"), "not the file"),
                            (lambda: (self.store / "files/Unit/include/Unit.swiftmodule").unlink(), "Unit.swiftmodule")):
            with self.subTest(why):
                shutil.rmtree(self.store)
                shutil.copytree(saved, self.store, symlinks=True)
                damage()
                self.assert_refused(why)

    def scratch_copy(self):
        saved = self.made.scratch / "saved"
        shutil.copytree(self.store, saved, symlinks=True)
        return saved

    def test_a_kept_build_older_than_a_day_is_refused(self):
        self.assert_refused("a day old", now=100 + first_build.TAKEN_SECONDS + 1)

    def test_a_build_not_told_what_it_was_made_from_is_kept_but_never_taken(self):
        (self.made.top / OUT / "made-from.json").unlink()
        self.made.keep()
        self.assertFalse((self.store / "made.json").exists())
        self.assert_refused("made.json")


class WholeInputs(unittest.TestCase):
    """What tools/build compares a kept build's making with, one kind of input at a time."""

    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-whole-inputs-")
        cls.addClassCleanup(scratch.cleanup)
        cls.tree = Path(scratch.name).resolve() / "tree"
        test_build_units.ReuseTests.make_tree(cls.tree)
        loader = importlib.machinery.SourceFileLoader("tools_build_whole_inputs", str(ROOT / "tools/build"))
        cls.tool = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        loader.exec_module(cls.tool)

    def inputs(self, prefix=""):
        with mock.patch.object(self.tool, "WT", str(self.tree)):
            return self.tool.whole_inputs("/nowhere/swiftc", self.tool.aac_library.Decoder({"prefix": prefix}, []))

    def test_optional_aac_is_compared_for_the_whole_build(self):
        before = self.inputs()
        after = self.inputs("/ffmpeg")
        self.assertEqual([name for name in before if before[name] != after[name]], ["AAC decoder"])

    def test_one_byte_in_any_file_the_build_reads_and_a_file_no_rule_knows_are_another_input(self):
        before = self.inputs()
        for path in ("Sources/SwiftUI/A.swift", "Sources/UIKit/build-module", "Sources/ObjCRuntime/build-frameworks",
                     "ThirdParty/some-font/font.ttf", "ThirdParty/unknown", "toolchain/SWIFT_VERSION", *self.tool.BUILD_SCRIPTS):
            with self.subTest(path):
                file = self.tree / path
                held = file.read_bytes() if file.exists() else None
                file.parent.mkdir(parents=True, exist_ok=True)
                with open(file, "ab") as f:
                    f.write(b" ")
                now = self.inputs()
                self.assertEqual([name for name in now if now[name] != before[name]], ["files"])
                file.unlink() if held is None else file.write_bytes(held)
                self.assertEqual(self.inputs(), before)

    def test_the_system_s_packages_the_compilers_the_commands_and_the_environment_are_each_compared(self):
        status = self.tree.parent / "status"
        status.write_text("Package: a\n")
        with mock.patch.object(build_units, "SYSTEM_PACKAGES", str(status)):
            before = self.inputs()
            self.assertEqual(self.inputs(), before)

            def other():
                now = self.inputs()
                return sorted(name for name in now if now[name] != before[name])

            status.write_text("Package: b\n")
            os.utime(status, ns=(1, 1))
            self.assertEqual(other(), ["system packages"])
        with mock.patch.object(build_units, "SYSTEM_PACKAGES", str(status)):
            before = self.inputs()
            with mock.patch.object(build_units, "toolchain_identity", return_value="newer"):
                self.assertEqual(other(), ["compilers"])
            with mock.patch.object(self.tool.shutil, "which", return_value="/elsewhere/clang"):
                self.assertIn("commands", other())
            for name in ("PATH", "CPATH", "LD_LIBRARY_PATH", "CCACHE_DIR", "SWIFT_EXEC", "LC_ALL"):
                with mock.patch.dict(self.tool.ENV, {name: "/other"}):
                    self.assertEqual(other(), ["environment"] if name != "PATH" else other(), name)
                    self.assertIn("environment", other(), name)
            with mock.patch.dict(self.tool.ENV, {"NASHI_ITEM": "another/item", "NASHI_COMPILER_THREADS": "3"}):
                self.assertEqual(other(), [])

    def test_an_entry_of_a_search_path_that_a_shell_repeats_counts_once(self):
        def told(value):
            with mock.patch.dict(self.tool.ENV, {name: value for name in self.tool.SEARCH_PATHS}):
                with mock.patch.object(self.tool, "WT", str(self.tree)):
                    return self.inputs()["environment"], self.tool.toolchain()

        once = told("/a:/b")
        self.assertEqual(told("/a:/a:/b:/a"), once)
        for other in ("/b:/a", "/a"):
            now = told(other)
            self.assertNotEqual(now[0], once[0], other)
            self.assertNotEqual(now[1], once[1], other)

    def test_a_link_out_of_what_is_compared_and_an_untold_compiler_cannot_be_compared(self):
        link = self.tree / "ThirdParty/out"
        link.symlink_to("/usr/lib")
        self.addCleanup(link.unlink)
        with self.assertRaisesRegex(first_build.Unusable, "links out of what is compared"):
            self.inputs()
        with self.assertRaisesRegex(first_build.Unusable, "compiler cannot be told"):
            self.tool.whole_inputs(None, self.tool.aac_library.Decoder({"prefix": ""}, []))

    def test_an_age_that_is_not_one_of_at_most_a_day_is_refused(self):
        inputs = {"files": "a"}
        first_build.still_taken({"from": inputs, "at": 100}, inputs, 100 + 86400)
        for at, now in ((100, 100 + 86401), (101, 100), (float("nan"), 100), (float("-inf"), 100)):
            with self.assertRaisesRegex(first_build.Unusable, "a day old"):
                first_build.still_taken({"from": inputs, "at": at}, inputs, now)

    def test_the_compared_scripts_hold_every_module_of_the_repository_the_build_scripts_load(self):
        modules = {path.stem: "harness/" + path.name for path in (ROOT / "harness").glob("*.py")}
        queue = ["tools/build", "tools/build-harfbuzz", "harness/limited", "toolchain/build",
                 "Sources/ObjCRuntime/build-frameworks", "Sources/UIKit/build-module"]
        loaded = set(queue)
        while queue:
            for node in ast.walk(ast.parse((ROOT / queue.pop()).read_bytes())):
                names = ([alias.name for alias in node.names] if isinstance(node, ast.Import)
                         else [node.module] if isinstance(node, ast.ImportFrom) else [])
                for name in names:
                    if name in modules and modules[name] not in loaded:
                        loaded.add(modules[name])
                        queue.append(modules[name])
        self.assertIn("harness/first_build.py", loaded)
        trees = tuple(tree + "/" for tree in self.tool.SOURCE_TREES)
        self.assertEqual([path for path in sorted(loaded)
                          if path not in self.tool.BUILD_SCRIPTS and not path.startswith(trees)], [])


class WorkBuildOfTheTool(unittest.TestCase):
    """harness/work_build.py on a scratch tree with a compiler for Work steps, and the items' builds."""

    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-work-build-tool-")
        cls.addClassCleanup(scratch.cleanup)
        cls.scratch = Path(scratch.name).resolve()
        cls.root = cls.scratch / "root"
        test_build_units.ReuseTests.make_tree(cls.root)
        for name in ("harness/env.sh", "harness/work_build.py", "harness/work_cpu.py", "harness/run_reaper.py",
                     "harness/long_run_worker.py"):
            shutil.copy2(ROOT / name, cls.root / name)
        # Says that a Work step can be built; the stand-in's compiler is the one for both kinds.
        (cls.root / "toolchain/build").write_text("import sys\nsys.exit(sys.argv[1:] != ['--work-usable'])\n")
        (cls.root / ".gitignore").write_text(".build/\nharness/state/\n.worktrees/\n__pycache__/\n")
        for args in (["config", "user.name", "Test"], ["config", "user.email", "test@example.invalid"], ["checkout", "-qb", "main"],
                     ["add", "."], ["commit", "-qm", "fixture"]):
            cls.git(*args)
        cls.first = cls.make()

    @classmethod
    def git(cls, *args):
        return subprocess.run(["git", *args], cwd=cls.root, check=True, capture_output=True, text=True, timeout=HANG_LIMIT).stdout.strip()

    @classmethod
    def make(cls):
        done = subprocess.run([sys.executable, "-B", "harness/work_build.py"], cwd=cls.root,
                              env=dict(os.environ, NASHI_EVERY_UNIT="", NASHI_BUILD_KIND=""), capture_output=True, text=True,
                              timeout=HANG_LIMIT)
        if done.returncode != 0:
            raise AssertionError(done.stdout + done.stderr)
        answer = json.loads(done.stdout.splitlines()[-1])
        if not answer["kept"]:
            raise AssertionError(done.stdout + done.stderr)
        return answer

    def made_in_checkout(self):
        lines = (self.root / work_build.CHECKOUT / ".build/logs/work-build.log").read_text().splitlines()
        return [line.split()[2].rstrip(":") for line in lines if line.startswith("tools/build: unit ") and " made in " in line]

    def built(self, tree, kind):
        with mock.patch.dict(os.environ, NASHI_BUILD_KIND=kind):
            return FirstBuildOfTheTool.built(tree)

    def item(self, name):
        tree = self.scratch / name
        self.git("worktree", "add", "-q", "--detach", str(tree), "main")
        self.addCleanup(self.git, "worktree", "remove", "--force", str(tree))
        return tree

    def test_an_item_copies_the_kept_work_build_and_makes_full_only_when_asked(self):
        self.assertTrue(self.first["every"])
        self.assertEqual(self.first["commit"], self.git("rev-parse", "main"))
        tree = self.item("unchanged")
        made, lines = self.built(tree, "work")
        self.assertEqual(made, [])
        self.assertTrue(any("copied the kept work build" in line for line in lines), lines)
        self.assertEqual((tree / OUT / "kind").read_text(), "work")
        self.assertFalse(os.path.lexists(str(tree / OUT) + "-full"))
        made, lines = self.built(tree, "full")
        self.assertTrue(any("no build is kept" in line for line in lines), lines)
        self.assertEqual((tree / OUT / "kind").read_text(), "full")

    def test_a_full_build_never_reads_the_work_build(self):
        made, lines = self.built(self.item("full"), "full")
        self.assertFalse(any("copied" in line for line in lines), lines)
        self.assertGreater(len(made), 5)

    def test_the_checkout_keeps_its_units_until_the_tools_change_or_a_day_passes(self):
        path = self.root / "Sources/SwiftUI/A.swift"
        saved = path.read_text()
        path.write_text(saved.replace('"\\(uiBody())', '"b\\(uiBody())'))
        self.git("commit", "-qm", "change", "--", "Sources/SwiftUI/A.swift")
        answer = self.make()
        self.assertEqual((answer["every"], answer["commit"]), (False, self.git("rev-parse", "main")))
        self.assertEqual([unit for unit in self.made_in_checkout() if unit != "nashi"], ["SwiftUI"])
        manifest = json.loads((self.root / first_build.WORK_STORE / "manifest.json").read_text())
        self.assertEqual(manifest["commit"], answer["commit"])
        state = self.root / "harness/state/work-build.json"
        for change in ({"tools": "other"}, {"full_at": time.time() - 90000}):
            state.write_text(json.dumps(dict(json.loads(state.read_text()), **change)))
            answer = self.make()
            self.assertEqual((answer["every"], answer["interface_differences"]), (True, []), change)
            self.assertGreater(len(self.made_in_checkout()), 5)
        # A build that was stopped in git leaves a lock that nobody else holds.
        lock = Path(subprocess.run(["git", "rev-parse", "--path-format=absolute", "--git-path", "index.lock"],
                                   cwd=self.root / work_build.CHECKOUT, check=True, capture_output=True, text=True,
                                   timeout=HANG_LIMIT).stdout.strip())
        lock.write_text("")
        self.assertFalse(self.make()["every"])
        self.assertFalse(lock.exists())


# The number of compiler jobs falls with the memory limit (harness/compiler_threads.py), also the
# number Sources/UIKit/build-module gives the compiler under harness/limited.
GIB = 1024 ** 3
# Stands in for swiftc: writes down what it is told and makes what build-module expects of it.
STUB_COMPILER = """#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import json, sys
words = sys.argv[1:]
def after(flag):
    return words[words.index(flag) + 1]
with open(__file__ + ".words", "w") as f:
    json.dump(words, f)
name = after("-module-name")
for path in (after("-emit-module-path"), after("-o"), after("-emit-symbol-graph-dir") + "/" + name + ".symbols.json"):
    open(path, "w").close()
"""


def jobs_environment(**more):
    return dict({name: value for name, value in os.environ.items() if name != "NASHI_COMPILER_THREADS"}, **more)


class JobsUnderLimits(unittest.TestCase):
    def threads(self, memory, cpus=32):
        with tempfile.TemporaryDirectory() as scratch:
            top = Path(scratch)
            (top / "cgroup").write_text("0::/a/b\n")
            (top / "a/b").mkdir(parents=True)
            (top / "a/memory.max").write_text("%s\n" % memory)
            with mock.patch.dict(os.environ, jobs_environment(), clear=True):
                return compiler_threads.allowed_threads(cpus, resource.RLIM_INFINITY, str(top / "cgroup"), str(top))

    def test_one_job_for_each_gib_of_the_memory_limit(self):
        self.assertEqual([self.threads(limit) for limit in ("max", 64 * GIB, 30 * GIB, 3 * GIB, GIB // 2)],
                         [32, 32, 30, 3, 1])


class JobsOfBuildModule(unittest.TestCase):
    def jobs(self, memory, **more):
        """The -j of the compile of QuartzCore under the memory limit `memory` of harness/limited; 1 without one."""
        with tempfile.TemporaryDirectory() as scratch:
            top = Path(scratch)
            compiler = top / "swiftc"
            compiler.write_text(STUB_COMPILER)
            compiler.chmod(0o755)
            (top / "frameworks").mkdir()
            (top / "frameworks/flags.json").write_text(json.dumps({"version": 1, "triple": "t", "swiftc": str(compiler), "clang": str(compiler),
                                                                   "swiftc_flags": [], "clang_flags": [], "link_flags": []}))
            (top / "sources").mkdir()
            (top / "sources/A.swift").write_text("// SPDX-License-Identifier: Apache-2.0\n")
            done = subprocess.run([str(ROOT / "harness/limited"), sys.executable, "-B", str(ROOT / "Sources/UIKit/build-module"),
                                   "--module", "QuartzCore", "--frameworks", str(top / "frameworks"), "--sources", str(top / "sources"),
                                   "--out", str(top / "out")], env=jobs_environment(NASHI_MEM_MAX=memory, **more),
                                  capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
            words = json.loads(Path(str(compiler) + ".words").read_text())
            return int(words[words.index("-j") + 1]) if "-j" in words else 1

    def test_the_jobs_fall_with_the_memory_limit(self):
        cpus = len(os.sched_getaffinity(0))
        self.assertEqual([self.jobs("8G"), self.jobs("2G")], [min(cpus, 8), min(cpus, 2)])

    def test_one_thread_gives_the_serial_build(self):
        self.assertEqual(self.jobs("8G", NASHI_COMPILER_THREADS="1"), 1)


SPIN = "import time\nwhile time.process_time() < 0.3: pass\n"
# A run as harness/work_build.py is: a subreaper whose processes end, one of them as an orphan.
RUN = """import subprocess, sys, time
sys.path.insert(0, sys.argv[1])
from long_run_worker import enable_subreaper
from run_reaper import collect_ended
import work_cpu
enable_subreaper()
record = work_cpu.Recorder(sys.argv[2])
spin = sys.argv[3]
child = subprocess.Popen([sys.executable, "-c", spin])
child.wait()
orphan = "import subprocess, sys; subprocess.Popen([sys.executable, '-c', sys.argv[1]], stdout=subprocess.DEVNULL)"
subprocess.run([sys.executable, "-c", orphan, spin], check=True)
while len(open("/proc/thread-self/children").read().split()):
    collect_ended(child)
    time.sleep(0.05)
record.sample()
print("sampled", flush=True)
sys.stdin.read()
"""


class WorkCpu(unittest.TestCase):
    def test_the_time_of_a_run_holds_ended_processes_and_orphans_and_no_other(self):
        with tempfile.TemporaryDirectory() as scratch:
            path = os.path.join(scratch, "record")
            other = subprocess.Popen([sys.executable, "-c", "while True: pass"])
            self.addCleanup(other.wait)
            self.addCleanup(other.kill)
            with subprocess.Popen([sys.executable, "-B", "-c", RUN, str(ROOT / "harness"), path, SPIN],
                                  stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as run:
                self.assertEqual(run.stdout.readline(), "sampled\n")
                record = work_cpu.read(path)
                recorded = work_cpu.seconds_between(record, 0, float("inf"))
                live = work_cpu.live_seconds(record)
                # Two spinners of 0.3 s each and the interpreters; not the loop beside the run.
                self.assertGreater(recorded, 0.55)
                self.assertGreaterEqual(live, recorded - 0.05)
                deadline = time.monotonic() + HANG_LIMIT
                while work_cpu.tree_seconds(other.pid) < live + 1:
                    self.assertLess(time.monotonic(), deadline)
                    time.sleep(0.1)
                self.assertLess(work_cpu.live_seconds(record), live + 0.5)
                run.stdin.close()
            self.assertIsNone(work_cpu.live_seconds(record))

    def test_each_interval_is_spread_over_its_time(self):
        record = {"intervals": [[10, 20, 5], [20, 22, 4]]}
        self.assertEqual(work_cpu.seconds_between(record, 15, 21), 4.5)
        self.assertEqual(work_cpu.seconds_between(record, 30, 40), 0)


if __name__ == "__main__":
    unittest.main()
