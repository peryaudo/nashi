#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of tools/next-work, the work queue read from BACKLOG.md, run by `make check` (tools/check).

Each test copies the real tools/next-work into a scratch repository whose harness/commit-main is a
stand-in that records its arguments and commits the named path.
"""
import json
import os
import shutil
import subprocess
import tempfile
import unittest
import sys

sys.path.append(os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
from hang_limit import HANG_LIMIT

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TOOL = os.path.join(REPO, "tools", "next-work")
HEADER = "# BACKLOG\n\nInput of `tools/next-work`.\n\n## Completed milestones: M0, M1, M2, M3\n\n"
COMMIT = """#!/bin/sh
set -e
printf '%s\\n' "$@" > "$(dirname "$0")/../commit-args"
git commit -qm "$3" -- "$1"
"""


class NextWorkTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.dir = os.path.realpath(self.tmp.name)
        for sub in ("tools", "harness"):
            os.mkdir(os.path.join(self.dir, sub))
        shutil.copy(TOOL, os.path.join(self.dir, "tools", "next-work"))
        shutil.copy(os.path.join(REPO, "harness", "root_index.py"), os.path.join(self.dir, "harness"))
        commit = os.path.join(self.dir, "harness", "commit-main")
        with open(commit, "w") as f:
            f.write(COMMIT)
        os.chmod(commit, 0o755)
        subprocess.run(["git", "init", "-q", "-b", "main", self.dir], check=True)
        subprocess.run(["git", "config", "user.email", "t@example.invalid"], cwd=self.dir, check=True)
        subprocess.run(["git", "config", "user.name", "t"], cwd=self.dir, check=True)

    def backlog(self, *lines):
        with open(os.path.join(self.dir, "BACKLOG.md"), "w") as f:
            f.write(HEADER + "".join(line + "\n" for line in lines))
        subprocess.run(["git", "add", "--", "BACKLOG.md"], cwd=self.dir, check=True)
        subprocess.run(["git", "commit", "-qm", "queue", "--", "BACKLOG.md"], cwd=self.dir, check=True)

    def read(self):
        with open(os.path.join(self.dir, "BACKLOG.md")) as f:
            return f.read()

    def run_tool(self, *args):
        return subprocess.run([os.path.join(self.dir, "tools", "next-work")] + list(args),
                              capture_output=True, text=True, cwd=self.dir)

    def queue(self):
        done = self.run_tool()
        self.assertEqual(done.returncode, 0, done.stderr)
        return json.loads(done.stdout)

    def test_dispatch_snapshot_lists_blocked_and_stuck_ids_and_all_runnable_items(self):
        # harness/next-work.md, version 1
        ready = [{"kind": "fix", "id": "A/task%d" % n, "goal": "Ready.", "milestone": 4} for n in range(21)]
        self.backlog("- [!] area A/stuck -- First. -- stuck: dirty",
                     "- [ ] fix A/blocked after=A/stuck -- Second.", "- [x] fix A/done -- Done.",
                     *["- [ ] fix %s -- Ready." % item["id"] for item in ready])
        self.assertEqual(self.queue()["runnable"], ready[:20])
        done = subprocess.run(["tools/next-work", "--stdin"], cwd=self.dir, input=self.read(),
                              capture_output=True, text=True, check=True)
        self.assertEqual(json.loads(done.stdout), {
            "milestone": 4, "running": [], "runnable": ready,
            "listed": sorted(["A/stuck", "A/blocked"] + [item["id"] for item in ready]),
            "item_lines": {item_id: len(HEADER.splitlines()) + offset for offset, item_id in
                           enumerate(["A/stuck", "A/blocked", "A/done"] + [item["id"] for item in ready])}})

    def test_only_a_first_app_heading_marks_an_item_as_the_first_apps(self):
        # harness/run-priority.md: the heading marks, not the id, the goal or a similar heading.
        self.backlog("## M6 Harness", "- [ ] fix A/first-app -- First app first.",
                     "## M14 First app first: the scenario (ADR-0261)", "- [ ] fix A/one -- One.",
                     "### A part of it", "- [ ] fix A/two -- Two.",
                     "## M10 first app first", "- [ ] fix A/case -- Case.",
                     "## M10 The First app first block", "- [ ] fix A/inside -- Inside.",
                     "## First app first", "- [ ] fix A/no-milestone -- None.",
                     "### M6 First app first", "- [ ] fix A/level -- Level.")
        work = self.queue()
        self.assertEqual({item["id"]: item.get("first_app", False) for item in work["runnable"]},
                         {"A/first-app": False, "A/one": True, "A/two": True, "A/case": False,
                          "A/inside": False, "A/no-milestone": False, "A/level": False})
        self.assertIs(work["first_app_listed"], True)
        snapshot = subprocess.run(["tools/next-work", "--stdin"], cwd=self.dir, input=self.read(),
                                  capture_output=True, text=True, check=True)
        self.assertEqual([item["id"] for item in json.loads(snapshot.stdout)["runnable"] if item.get("first_app")],
                         ["A/one", "A/two"])

    def test_the_first_app_is_listed_while_any_live_line_of_it_is_left(self):
        for line, listed in (("- [!] fix A/one -- One. -- stuck: x", True), ("- [ ] fix A/one after=B/x -- One.", True),
                             ("- [x] fix A/one -- One.", False), ("No line.", False)):
            with self.subTest(line=line):
                self.backlog("## M14 First app first", line, "## M6 Harness", "- [ ] fix B/x -- X.")
                self.assertEqual(self.queue().get("first_app_listed", False), listed)

    def ranked(self):
        work = self.queue()
        snapshot = subprocess.run(["tools/next-work", "--stdin"], cwd=self.dir, input=self.read(),
                                  capture_output=True, text=True, check=True)
        self.assertEqual(json.loads(snapshot.stdout).get("first_rank"), work.get("first_rank"))
        return work.get("first_rank"), [item["id"] for item in work["runnable"] if item.get("first_rank")]

    def test_the_first_rank_is_the_first_apps_app_line_and_what_it_reaches_by_after(self):
        # harness/run-priority.md: any number of steps, any heading, stuck lines among them; a done
        # or missing line is gone; a later or outside app line starts nothing.
        self.backlog("## M6 Harness", "- [ ] app App/outside after=A/unneeded -- Outside.",
                     "- [ ] fix A/deep -- Deep.", "- [ ] fix A/unneeded -- Unneeded.",
                     "- [ ] fix A/behind-done -- Behind a done line.",
                     "## M14 First app first", "- [x] app App/done after=A/unneeded -- Done.",
                     "- [ ] fix A/aside -- Aside.",
                     "- [ ] app App/build after=A/stuck,A/done,A/gone,A/side -- Build.",
                     "- [!] fix A/stuck after=A/middle -- Stuck. -- stuck: x",
                     "- [ ] fix A/middle after=A/deep,A/stuck -- Middle, in a cycle.",
                     "- [x] fix A/done after=A/behind-done -- Done.",
                     "- [ ] fix A/side -- Side.",
                     "- [ ] app App/second after=A/unneeded -- Second.")
        self.assertEqual(self.ranked(), (["A/deep", "A/middle", "A/side", "A/stuck", "App/build"], ["A/deep", "A/side"]))

    def test_an_item_joins_and_leaves_the_first_rank_with_the_backlog(self):
        for after, rank in (("A/one", ["A/one", "App/build"]), ("A/two", ["A/two", "App/build"])):
            with self.subTest(after=after):
                self.backlog("## M14 First app first", "- [ ] app App/build after=%s -- Build." % after,
                             "- [ ] fix A/one -- One.", "- [ ] fix A/two -- Two.")
                self.assertEqual(self.ranked(), (rank, [after]))

    def test_there_is_no_first_rank_without_the_apps_line(self):
        for line in ("- [x] app App/build after=A/one -- Done.", "- [ ] fix App/build after=A/one -- Not an app."):
            with self.subTest(line=line):
                self.backlog("## M14 First app first", line, "- [ ] fix A/one -- One.",
                             "## M20 Apps", "- [ ] app App/other after=A/one -- Outside.")
                work = self.queue()
                self.assertNotIn("first_rank", work)
                self.assertEqual(self.ranked(), (None, []))
                self.assertIs(work["first_app_listed"], True)

    def test_pause_is_reported_and_holds_only_the_default_runnable_list(self):
        line = "- [ ] fix A/one -- First."
        for review in ("1970-01-01T00:16:40Z", "1970-01-01T01:16:40+01:00", "1970-01-01T00:16:40"):
            with self.subTest(review=review):
                self.backlog(line, f"- pause: Wait for repair review={review}")
                work = self.queue()
                pause = {"reason": "Wait for repair", "review": review, "review_at": 1000}
                self.assertEqual(work["planner_pause"], pause)
                self.assertEqual(work["runnable"], [])
                snapshot = subprocess.run(["tools/next-work", "--stdin"], cwd=self.dir, input=self.read(),
                                          capture_output=True, text=True, check=True)
                work = json.loads(snapshot.stdout)
                self.assertEqual(work["planner_pause"], pause)
                self.assertEqual([row["id"] for row in work["runnable"]], ["A/one"])

    def test_malformed_pauses_are_diagnosed_without_holding_items(self):
        valid = "- pause: Wait review=1970-01-01T00:16:40Z"
        for lines in (("- pause: review=1970-01-01T00:16:40Z",), ("- pause: Wait",),
                      ("- pause: Wait review=tomorrow",), ("- pause: Wait review=2026-02-29T00:00Z",),
                      ("- pause: Wait review=2026-12-14T00:00+01:60",), (valid, valid)):
            with self.subTest(lines=lines):
                self.backlog("- [ ] fix A/one -- First.", *lines)
                work = self.queue()
                self.assertIn("error", work["planner_pause"])
                self.assertEqual([row["id"] for row in work["runnable"]], ["A/one"])

    def test_done_deletes_the_line_and_commits(self):
        self.backlog("- [ ] fix A/one -- First.", "- [ ] fix A/two -- Second.")
        done = self.run_tool("--done", "A/one")
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertEqual(self.read(), HEADER + "- [ ] fix A/two -- Second.\n")
        with open(os.path.join(self.dir, "commit-args")) as f:
            args = f.read().split("\n")
        self.assertEqual(args[:2], ["BACKLOG.md", "-m"])
        self.assertTrue(args[2].startswith("[M4][backlog] Close A/one"), args[2])

    def test_done_of_a_missing_item_fails_and_writes_nothing(self):
        self.backlog("- [ ] fix A/one -- First.")
        done = self.run_tool("--done", "A/none")
        self.assertNotEqual(done.returncode, 0)
        self.assertEqual(self.read(), HEADER + "- [ ] fix A/one -- First.\n")
        self.assertFalse(os.path.exists(os.path.join(self.dir, "commit-args")))

    def test_update_subject_fits_with_the_real_hook(self):
        hook = os.path.join("harness", "git-hooks", "commit-msg")
        for option, action, extra in (("--done", "Close", ()), ("--stuck", "Mark stuck", ("blocked",))):
            for item, completed in (("A/one", "3"), ("A/" + "a" * 32, "3"),
                                    ("A/" + "a" * 198, "3"), ("A/one", "9" * 80)):
                with self.subTest(option=option, item=item, completed=completed):
                    backlog = os.path.join(self.dir, "BACKLOG.md")
                    with open(backlog, "w") as f:
                        f.write(HEADER.replace("M0, M1, M2, M3", f"M{completed}"))
                        f.write(f"- [ ] fix {item} -- First.\n")
                    self.git("config", "core.hooksPath", ".git/hooks")
                    self.git("add", "--", "BACKLOG.md")
                    self.git("commit", "-qm", "[M4][backlog] Set up queue", "-m", "Test an update.", "--", "BACKLOG.md")
                    shutil.copy2(os.path.join(REPO, hook), os.path.join(self.dir, ".git", "hooks", "commit-msg"))
                    before = self.git("rev-parse", "HEAD")
                    result = self.run_tool(option, item, *extra)
                    self.assertEqual(result.returncode, 0, result.stderr)
                    self.assertNotEqual(self.git("rev-parse", "HEAD"), before)
                    expected = f"[M4][backlog] {action} {item}"
                    if len(item) == 200:
                        expected = f"[M4][backlog] {action} item"
                    if len(completed) == 80:
                        expected = f"[M0][backlog] {action} item"
                    subject = self.git("log", "-1", "--format=%s").rstrip("\n")
                    self.assertEqual(subject, expected)
                    self.assertLessEqual(len(subject), 72)
                    body = self.git("log", "-1", "--format=%b").splitlines()
                    self.assertIn(f"Backlog item: {item}", body)
                    self.assertIn(f"Milestone: M{int(completed) + 1}", body)

    def git(self, *args):
        return subprocess.run(["git", *args], cwd=self.dir,
                              capture_output=True, text=True, check=True).stdout

    def test_update_requires_the_regular_backlog_at_its_exact_path(self):
        self.backlog("- [ ] fix A/one -- First.")
        original = self.read()
        path = os.path.join(self.dir, "BACKLOG.md")
        os.rename(path, os.path.join(self.dir, "backlog.md"))
        with open(os.path.join(self.dir, ".BACKLOG.md"), "w") as f:
            f.write(original)
        for kind in ("missing", "symlink", "fifo", "directory"):
            with self.subTest(kind=kind):
                if kind == "symlink":
                    os.symlink("backlog.md", path)
                elif kind == "fifo":
                    os.unlink(path)
                    os.mkfifo(path)
                elif kind == "directory":
                    os.unlink(path)
                    os.mkdir(path)
                failed = subprocess.run(["tools/next-work", "--done", "A/one"], cwd=self.dir,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual((failed.returncode, failed.stderr),
                                 (1, "next-work: BACKLOG.md is missing or not a regular file\n"))
        for name in ("backlog.md", ".BACKLOG.md"):
            with open(os.path.join(self.dir, name)) as f:
                self.assertEqual(f.read(), original)
        self.assertFalse(os.path.exists(os.path.join(self.dir, "commit-args")))

    def test_update_refuses_duplicate_or_malformed_lines(self):
        line = "- [ ] fix A/one -- First."
        self.backlog(line, line)
        failed = self.run_tool("--done", "A/one")
        self.assertEqual((failed.returncode, failed.stderr), (1, "next-work: BACKLOG.md:8: duplicate item A/one\n"))
        self.backlog(line, "- [ ] fix A/two")
        failed = self.run_tool("--stuck", "A/one", "blocked")
        self.assertEqual((failed.returncode, failed.stderr), (1, "next-work: BACKLOG.md:8: malformed item\n"))
        self.assertFalse(os.path.exists(os.path.join(self.dir, "commit-args")))

    def test_done_of_a_stuck_item_deletes_it(self):
        self.backlog("- [!] fix A/one -- First. -- stuck: dirty", "- [ ] fix A/two -- Second.")
        self.assertEqual(self.run_tool("--done", "A/one").returncode, 0)
        self.assertEqual(self.read(), HEADER + "- [ ] fix A/two -- Second.\n")

    def test_after_is_satisfied_once_the_line_is_gone(self):
        self.backlog("- [ ] area A/one -- First.", "- [ ] fix A/two after=A/one -- Second.")
        self.assertEqual([i["id"] for i in self.queue()["runnable"]], ["A/one"])
        self.assertEqual(self.run_tool("--done", "A/one").returncode, 0)
        self.assertEqual([i["id"] for i in self.queue()["runnable"]], ["A/two"])

    def test_after_on_a_stuck_line_waits(self):
        self.backlog("- [!] area A/one -- First. -- stuck: dirty", "- [ ] fix A/two after=A/one -- Second.")
        self.assertEqual(self.queue()["runnable"], [])

    def test_after_on_a_ticked_line_left_by_hand_is_satisfied(self):
        self.backlog("- [x] area A/one -- First.", "- [ ] fix A/two after=A/one,A/three -- Second.")
        self.assertEqual([i["id"] for i in self.queue()["runnable"]], ["A/two"])

    def test_stuck_appends_one_reason_and_replaces_an_earlier_one(self):
        self.backlog("- [ ] fix A/one after=A/zero -- First goal.")
        self.assertEqual(self.run_tool("--stuck", "A/one", "the build\nfailed").returncode, 0)
        self.assertEqual(self.read(), HEADER + "- [!] fix A/one after=A/zero -- First goal. -- stuck: the build failed\n")
        self.assertEqual(self.run_tool("--stuck", "A/one", "dirty").returncode, 0)
        self.assertEqual(self.read(), HEADER + "- [!] fix A/one after=A/zero -- First goal. -- stuck: dirty\n")

    def test_stuck_rewrites_the_old_parenthesized_reason(self):
        self.backlog("- [!] fix A/one -- First goal. (stuck: old)")
        self.assertEqual(self.run_tool("--stuck", "A/one", "new").returncode, 0)
        self.assertEqual(self.read(), HEADER + "- [!] fix A/one -- First goal. -- stuck: new\n")

    def test_stuck_items_are_not_runnable(self):
        self.backlog("- [!] fix A/one -- First. -- stuck: dirty", "- [ ] fix A/two -- Second.")
        self.assertEqual([i["id"] for i in self.queue()["runnable"]], ["A/two"])

    def test_milestone_is_one_past_the_last_completed(self):
        self.backlog("- [ ] fix A/one -- First.")
        self.assertEqual(self.queue()["milestone"], 4)

    def test_milestone_follows_the_item_section(self):
        self.backlog("- [ ] fix A/one -- First.", "## M5 Next",
                     "- [ ] fix A/two -- Second.", "### Details",
                     "- [ ] fix A/three -- Third.", "## Miscellaneous",
                     "- [ ] fix A/four -- Fourth.")
        expected = [("A/one", 4), ("A/two", 5), ("A/three", 5), ("A/four", 4)]
        snapshot = subprocess.run(["tools/next-work", "--stdin"], cwd=self.dir, input=self.read(),
                                  capture_output=True, text=True, check=True)
        for work in (self.queue(), json.loads(snapshot.stdout)):
            self.assertEqual(work["milestone"], 4)
            self.assertEqual([(row["id"], row["milestone"]) for row in work["runnable"]], expected)
        for item, number in expected:
            with self.subTest(item=item):
                stuck = self.run_tool("--stuck", item, "blocked")
                self.assertEqual(stuck.returncode, 0, stuck.stderr)
                self.assertEqual(self.git("log", "-1", "--format=%s").strip(),
                                 f"[M{number}][backlog] Mark stuck {item}")
                done = self.run_tool("--done", item)
                self.assertEqual(done.returncode, 0, done.stderr)
                self.assertEqual(self.git("log", "-1", "--format=%s").strip(),
                                 f"[M{number}][backlog] Close {item}")


if __name__ == "__main__":
    unittest.main()
