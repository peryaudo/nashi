#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Landings that wait in line are built once and land together (land-result.md, "Groups").

The landings are the real harness/land in the scratch repository of test_land_builds, whose stand-in
for tools/build names the worktree of each build and type-checks its Sources/ together.
"""
import contextlib
import fcntl
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
sys.path.append(str(ROOT / "harness/tests"))
from hang_limit import HANG_LIMIT
import test_land_builds

GROUP = "_land-group"
# Waits in the build of the group until the test says to go on.
HELD = "touch .git/building\nwhile [ ! -f .git/go ]; do sleep 0.05; done\n"


class LandGroupTests(test_land_builds.LineCase):
    def setUp(self):
        super().setUp()
        # The landing that checks this file sets it, which changes what a conflict answers.
        self.env.pop("NASHI_REBASE_OWNERS", None)

    @contextlib.contextmanager
    def locked(self, name):
        with open(self.root / ".git" / name, "w") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            yield

    def line_up(self, *names):
        """The items' landings, waiting in this order behind a line that the test holds."""
        with self.locked("nashi-land.lock"):
            return [self.join_line(name) for name in names]

    def said(self, process):
        said, errors = process.communicate(timeout=HANG_LIMIT)
        self.assertTrue(said, errors)
        return json.loads(said)

    def sources(self):
        return {path.removeprefix("Sources/") for path in self.on_main() if path.startswith("Sources/")}

    def files_of(self, commit):
        return self.git("show", "--name-only", "--format=", commit).split()

    def assert_group(self, answers, *names):
        for answer, name in zip(answers, names):
            self.assertEqual(answer["group"], ["Demo/" + other for other in names], answer)
            self.assertEqual(self.files_of(answer["commit"]), [f"Sources/{name.lower()}.swift"], answer)
            self.git("merge-base", "--is-ancestor", answer["commit"], "main")
            self.assertFalse((self.root / f".worktrees/Demo_{name}").exists())

    def left(self):
        return [path.name for path in (self.root / ".git/nashi-group").iterdir()]

    def test_three_landings_in_line_land_with_one_build(self):
        with self.locked("nashi-land.lock"):
            processes = [self.join_line(name) for name in ("A", "B", "C")]
            # The stand-in's build from scratch, which a landing keeps.
            self.write(f".git/during-build-{GROUP}", f"mkdir -p .worktrees/{GROUP}/.build/nashi-target\n"
                                                     f": > .worktrees/{GROUP}/.build/nashi-target/all-made\n")
        answers = [self.answer(process) for process in processes]
        self.assertEqual(self.builds(), [GROUP])
        self.assert_group(answers, "A", "B", "C")
        self.assertLessEqual({"a.swift", "b.swift", "c.swift", "fora.swift", "forb.swift", "forc.swift"},
                             self.sources())
        self.assertTrue(all(answer["built_s"] > 0 for answer in answers), answers)
        self.assertEqual((self.root / ".git/kept").read_text().split()[1], self.head("main"))
        record = json.loads((self.root / "harness/state/built-main.json").read_text())
        self.assertEqual(record["commits"][-1], self.head("main"))
        self.assertEqual(self.left(), [])

    def test_a_group_that_cannot_be_formed_leaves_the_holder_to_build_before_it_merges(self):
        # A file where the worktree of the group goes.
        self.write(f".worktrees/{GROUP}", "")
        with self.locked("nashi-land.lock"):
            processes = [self.join_line(name) for name in ("A", "B")]
            self.write(".git/during-build-Demo_A", "git ls-tree --name-only main Sources/ > .git/main-at-build\n")
        first, second = (self.answer(process) for process in processes)
        self.assertIn("not a directory", first["group_failed"])
        self.assertEqual(self.builds(), ["Demo_A", "Demo_B"])
        self.assertNotIn("Sources/a.swift", (self.root / ".git/main-at-build").read_text().split())
        self.assertFalse(any("group" in answer for answer in (first, second)))
        self.assertLessEqual({"a.swift", "b.swift"}, self.sources())

    def test_a_group_is_formed_in_the_order_of_the_line(self):
        with self.locked("nashi-land.lock"):
            plain, ranked, late = [self.join_line(name) for name in ("Plain", "Ranked", "Late")]
            self.write("BACKLOG.md", test_land_builds.RANKED)
            self.git("add", "--", "BACKLOG.md")
            self.git("commit", "-qm", "ranks")
        answers = [self.answer(process) for process in (ranked, plain, late)]
        self.assert_group(answers, "Ranked", "Plain", "Late")
        self.assertEqual(self.builds(), [GROUP])

    def test_a_group_takes_at_most_three_along(self):
        processes = self.line_up("A", "B", "C", "D", "E")
        answers = [self.answer(process) for process in processes]
        self.assert_group(answers[:4], "A", "B", "C", "D")
        self.assertNotIn("group", answers[4])
        self.assertEqual(self.builds(), [GROUP, "Demo_E"])

    def test_a_clash_fails_the_group_and_then_only_the_second_item(self):
        with self.locked("nashi-land.lock"):
            processes = []
            for name, text in (("First", "func greet() {}\n"), ("Second", "func greet() {}\n"),
                               ("Third", "func third() {}\n")):
                self.item(name, f"Sources/{name.lower()}.swift", text)
                self.during("check", name, self.writes(f"Sources/for{name.lower()}.swift"))
                processes.append(self.start(name))
                self.blocked(processes[-1])
        first, second, third = (self.said(process) for process in processes)
        self.assertEqual([first["status"], second["status"], third["status"]],
                         ["merged", "check-failed", "merged"], (first, second, third))
        # One build of the group, then one of each in their order, none grouped again.
        self.assertEqual(self.builds(), [GROUP, "Demo_First", "Demo_Second", "Demo_Third"])
        self.assertIn("invalid redeclaration of 'greet()'", Path(second["output"]).read_text())
        self.assertNotIn("second.swift", self.sources())
        self.assertLessEqual({"first.swift", "third.swift"}, self.sources())
        self.assertFalse(any("group" in answer for answer in (first, second, third)))

    def test_a_conflict_leaves_the_group_and_is_reported_behind_it(self):
        # B conflicts with A and waits for it before its check; it is in line with it once that wait ran out.
        self.env["NASHI_LANDING_CLASH_WAIT_S"] = "1"
        with self.locked("nashi-land.lock"):
            processes = []
            for name, path in (("A", "a"), ("B", "a"), ("C", "c")):
                self.item(name, f"Sources/{path}.swift", f"func of{name}() {{}}\n")
                self.during("check", name, self.writes(f"Sources/for{name.lower()}.swift"))
                processes.append(self.start(name))
                self.blocked(processes[-1])
        first, second, third = (self.said(process) for process in processes)
        self.assertEqual([first["status"], second["status"], third["status"]], ["merged", "conflict", "merged"],
                         (first, second, third))
        self.assertEqual(second["paths"], ["Sources/a.swift"])
        self.assertEqual(second["clashes"], [dict(item="Demo/A", ended=False, declarations=[],
                                                  files=["Sources/a.swift"])])
        self.assert_group([first, third], "A", "C")
        self.assertEqual(self.builds(), [GROUP])
        self.assertEqual(self.git("show", "main:Sources/a.swift"), "func ofA() {}\n")
        self.assertEqual(self.git("status", "--porcelain", where=self.root / ".worktrees/Demo_B"), "")

    def test_a_landing_with_an_item_command_is_not_taken_along(self):
        with self.locked("nashi-land.lock"):
            first = self.join_line("A")
            self.item("B", "Sources/b.swift", "func b() {}\n")
            self.during("check", "B", self.writes("Sources/forb.swift"))
            second = subprocess.Popen(["harness/land", "Demo/B", "--command", "true"], cwd=self.root, env=self.env,
                                      stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
            self.addCleanup(second.kill)
            self.blocked(second)
            third = self.join_line("C")
        answers = [self.answer(process) for process in (first, second, third)]
        self.assert_group([answers[0], answers[2]], "A", "C")
        self.assertNotIn("group", answers[1])
        self.assertEqual(answers[1]["command"]["exit"], 0)
        self.assertEqual(self.builds(), [GROUP, "Demo_B"])

    def built_with(self, script, *names):
        with self.locked("nashi-land.lock"):
            processes = [self.join_line(name) for name in names]
            self.write(f".git/during-build-{GROUP}", "set -e\n" + script)
        return processes

    def test_a_backlog_commit_during_the_build_needs_no_second_one(self):
        processes = self.built_with(self.writes("BACKLOG.md", "# during the build\n"), "A", "B")
        self.assert_group([self.answer(process) for process in processes], "A", "B")
        self.assertEqual(self.builds(), [GROUP])
        self.assertEqual(self.git("show", "main:BACKLOG.md"), "# during the build\n")

    def test_code_brought_during_the_build_is_built_again(self):
        processes = self.built_with(self.writes("Sources/late.swift"), "A", "B")
        self.assert_group([self.answer(process) for process in processes], "A", "B")
        self.assertEqual(self.builds(), [GROUP, GROUP])
        self.assertIn("late.swift", self.sources())

    def assert_others_land_without(self, dead, processes, *others):
        answers = [self.answer(process) for process in processes]
        self.assert_group(answers, *others)
        self.assertNotIn(f"{dead.lower()}.swift", self.sources())
        self.assertTrue((self.root / f".worktrees/Demo_{dead}").is_dir())

    def test_a_holder_killed_during_the_build_takes_nothing_to_main(self):
        holder, *others = self.built_with(HELD, "A", "B", "C")
        self.wait_for((self.root / ".git/building").exists, holder)
        os.killpg(holder.pid, signal.SIGKILL)
        self.assert_others_land_without("A", others, "B", "C")

    def test_a_holder_killed_before_the_fast_forward_takes_nothing_to_main(self):
        with self.locked("nashi-land.lock"):
            holder, *others = [self.join_line(name) for name in ("A", "B", "C")]
            main = open(self.root / ".git/nashi-main.lock", "w")
            self.addCleanup(main.close)
            fcntl.flock(main, fcntl.LOCK_EX)
        self.wait_for(lambda: self.builds() == [GROUP], holder)
        self.blocked(holder)
        os.killpg(holder.pid, signal.SIGKILL)
        holder.wait(timeout=HANG_LIMIT)
        self.assertNotIn("b.swift", self.sources())
        main.close()
        self.assert_others_land_without("A", others, "B", "C")

    def member_ends_during_the_build(self, number):
        holder, second, third = self.built_with(HELD, "A", "B", "C")
        self.wait_for((self.root / ".git/building").exists, holder)
        os.kill(third.pid, number)
        if number == signal.SIGKILL:
            third.wait(timeout=HANG_LIMIT)
        else:
            self.wait_for(lambda: Path(f"/proc/{third.pid}/stat").read_text().rpartition(")")[2].split()[0] == "T",
                          third)
        self.write(".git/go", "")
        self.assert_others_land_without("C", [holder, second], "A", "B")
        self.assertEqual(self.builds(), [GROUP, GROUP])
        return third

    def test_a_member_killed_during_the_build_is_left_out_of_a_new_one(self):
        self.member_ends_during_the_build(signal.SIGKILL)

    def test_a_member_stopped_during_the_build_is_left_out_and_lands_later(self):
        third = self.member_ends_during_the_build(signal.SIGSTOP)
        os.kill(third.pid, signal.SIGCONT)
        self.assertNotIn("group", self.answer(third))
        self.assertIn("c.swift", self.sources())

    def test_a_member_killed_before_the_fast_forward_is_left_out(self):
        with self.locked("nashi-land.lock"):
            holder, second, third = [self.join_line(name) for name in ("A", "B", "C")]
            main = open(self.root / ".git/nashi-main.lock", "w")
            self.addCleanup(main.close)
            fcntl.flock(main, fcntl.LOCK_EX)
        self.wait_for(lambda: self.builds() == [GROUP], holder)
        self.blocked(holder)
        third.kill()
        third.wait(timeout=HANG_LIMIT)
        main.close()
        self.assert_others_land_without("C", [holder, second], "A", "B")
        self.assertEqual(self.builds(), [GROUP, GROUP])

    def test_a_holder_killed_after_the_fast_forward_leaves_the_whole_group_landed(self):
        with self.locked("nashi-land.lock"):
            holder, *others = [self.join_line(name) for name in ("A", "B", "C")]
            self.write(".git/hooks/post-merge", f"#!/bin/sh\nkill -9 {holder.pid}\n")
            (self.root / ".git/hooks/post-merge").chmod(0o755)
        holder.wait(timeout=HANG_LIMIT)
        self.assertEqual(holder.returncode, -signal.SIGKILL)
        answers = [self.answer(process) for process in others]
        for answer, name in zip(answers, ("B", "C")):
            self.assertEqual(answer["group"], ["Demo/A", "Demo/B", "Demo/C"])
            self.assertEqual(self.files_of(answer["commit"]), [f"Sources/{name.lower()}.swift"])
        record = json.loads((self.root / "harness/state/built-main.json").read_text())
        self.assertEqual(record["commits"][-1], self.head("main"))
        again = self.land("A")
        self.assertEqual((again["status"], again["group"]), ("merged", answers[0]["group"]), again)
        self.assertEqual(self.files_of(again["commit"]), ["Sources/a.swift"])
        self.assertEqual(self.builds(), [GROUP])
        self.assertLessEqual({"a.swift", "b.swift", "c.swift"}, self.sources())


if __name__ == "__main__":
    unittest.main()
