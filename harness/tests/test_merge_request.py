#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/merge-request, run by `make check`, which also runs test_commit_msg.py,
test_next_work.py, test_item_revert.py, test_api_docs_merge.py, test_merge_scope.py,
test_long_run.py, test_regressions_gate.py, test_usage_log.py, test_merge_daemon.py, and
test_step.py through
this file.

Each test builds a throwaway repository with a root worktree on main and a shard worktree on
shard-0, and runs the real script in the shard. The repository's `make check` fails when a file
named FAIL_CHECK exists and appends a line to $CHECK_LOG every time it runs, so a test can tell
whether the judges ran. Its harness/push-main is a stub that pushes nowhere.
"""
import json
import os
import subprocess
import sys
import tempfile
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "merge-request")
ITEM = os.path.join(os.path.dirname(SCRIPT), "item")
LOST_PREFIX = "not judged (lost): "


CO = "Co-Authored-By: Someone <s@example.invalid>"
UNIT_A = "[M1][x] Unit a\n\nBody.\n\nItem: U/a\n"


class MergeRequestTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        base = os.path.realpath(self.tmp.name)
        self.root = os.path.join(base, "repo")
        self.shard = os.path.join(self.root, ".worktrees", "shard-0")
        self.check_log = os.path.join(base, "check.log")
        self.push_log = os.path.join(base, "push.log")
        self.env = {
            "PATH": os.environ["PATH"], "HOME": base, "LC_ALL": "C.UTF-8",
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid",
            "CHECK_LOG": self.check_log, "PUSH_LOG": self.push_log,
        }
        os.makedirs(os.path.join(self.root, "harness"))
        self.git(self.root, "init", "-q", "-b", "main")
        self.write(self.root, "Makefile", "check:\n\t@echo ran >> \"$$CHECK_LOG\"\n\t@test ! -e FAIL_CHECK\n")
        self.write(self.root, ".gitignore", ".worktrees/\nharness/state/\nignored.txt\n")
        self.write(self.root, "harness/critical-paths.txt", "# globs\ncrit/**\n")
        self.write(self.root, "harness/push-main", "#!/bin/sh\necho pushed >> \"$PUSH_LOG\"\n")
        os.chmod(os.path.join(self.root, "harness/push-main"), 0o755)
        for name in ("a.txt", "b.txt", "other.txt", "dir/inner.txt", "crit/core.txt"):
            self.write(self.root, name, "base\n")
        self.git(self.root, "add", "--", "Makefile", ".gitignore", "harness", "a.txt", "b.txt", "other.txt", "dir", "crit")
        self.git(self.root, "commit", "-q", "-m", "base")
        self.git(self.root, "worktree", "add", "-q", "-b", "shard-0", self.shard, "main")

    # Helpers

    def git(self, cwd, *args):
        proc = subprocess.run(["git", "-C", cwd] + list(args), env=self.env, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, "git %s: %s%s" % (" ".join(args), proc.stdout, proc.stderr))
        return proc.stdout

    def write(self, top, name, text):
        path = os.path.join(top, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)

    def commit(self, item, files, removed=()):
        """Commits files ({name: text}) and removals in the shard as one commit of the unit."""
        self.clock = getattr(self, "clock", 1700000000) + 60
        for name, text in files.items():
            self.write(self.shard, name, text)
            self.git(self.shard, "add", "--", name)
        for name in removed:
            self.git(self.shard, "rm", "-q", "--", name)
        date = "%d +0000" % self.clock
        proc = subprocess.run(
            ["git", "-C", self.shard, "commit", "-q", "-m", "[M1][x] change %d (item: %s)" % (self.clock, item),
             "--"] + list(files) + list(removed),
            env=dict(self.env, GIT_AUTHOR_DATE=date, GIT_COMMITTER_DATE=date), capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)

    def commit_as(self, message, files, top=None):
        """Commits files ({name: text}) with the whole message given, and returns the commit's name."""
        top = top or self.shard
        self.clock = getattr(self, "clock", 1700000000) + 60
        for name, text in files.items():
            self.write(top, name, text)
            self.git(top, "add", "--", name)
        date = "%d +0000" % self.clock
        proc = subprocess.run(["git", "-C", top, "commit", "-q", "-F", "-", "--"] + list(files), input=message,
                              env=dict(self.env, GIT_AUTHOR_DATE=date, GIT_COMMITTER_DATE=date), capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        return self.git(top, "rev-parse", "HEAD").strip()

    def listed(self, item):
        """What the real harness/item lists as the unit's commits in the shard."""
        proc = subprocess.run([ITEM, "commits", item], cwd=self.shard, env=self.env, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return [line for line in proc.stdout.splitlines() if line]

    def assertRefusedForCommits(self, result, before, expected):
        """expected: [(commit, paths)] in the order of the commits."""
        self.assertLost(result, before)
        self.assertIn('unmerged commits without a readable trailer "Item: <id>" on paths this unit\'s commits touch', result["reason"])
        lines = result["detail"].split("\n")
        self.assertEqual(len(lines), len(expected), result)
        for line, (sha, paths) in zip(lines, expected):
            self.assertTrue(line.startswith(sha[:12] + " "), line)
            self.assertTrue(line.endswith(": " + ", ".join(sorted(paths))), line)
        self.assertEqual(self.checks_run(), 0, "a refused request must not run the judges")

    def request(self, item, reviewers=1, json_output=True, extra=()):
        argv = [sys.executable, SCRIPT, "--item", item, "--reviewers", str(reviewers)] + list(extra)
        if json_output:
            argv.append("--json")
        proc = subprocess.run(argv, cwd=self.shard, env=self.env, capture_output=True, text=True, timeout=120)
        if not json_output:
            return proc
        self.assertIn(proc.returncode, (0, 1), proc.stdout + proc.stderr)
        result = json.loads(proc.stdout)
        result["exit"] = proc.returncode
        return result

    def main_sha(self):
        return self.git(self.root, "rev-parse", "main").strip()

    def on_main(self, name):
        proc = subprocess.run(["git", "-C", self.root, "show", "main:" + name], env=self.env, capture_output=True, text=True)
        return proc.stdout if proc.returncode == 0 else None

    def checks_run(self):
        if not os.path.exists(self.check_log):
            return 0
        with open(self.check_log) as f:
            return len(f.readlines())

    def assertMerged(self, result):
        self.assertEqual((result["merged"], result["status"], result["judged"], result["exit"]),
                         (True, "merged", True, 0), result)
        self.assertEqual(result["main"], self.main_sha())

    def assertLost(self, result, before):
        self.assertEqual((result["merged"], result["status"], result["judged"], result["exit"]),
                         (False, "lost", False, 1), result)
        self.assertTrue(result["reason"].startswith(LOST_PREFIX), result)
        self.assertEqual(self.main_sha(), before)

    def assertSendback(self, result, before):
        self.assertEqual((result["merged"], result["status"], result["judged"], result["exit"]),
                         (False, "sendback", True, 1), result)
        self.assertFalse(result["reason"].startswith(LOST_PREFIX), result)
        self.assertEqual(self.main_sha(), before)

    def assertRefusedForOverlap(self, result, before, paths):
        self.assertLost(result, before)
        self.assertIn("uncommitted files on paths this unit's commits touch", result["reason"])
        self.assertEqual(result["detail"].split("\n"), sorted(paths))
        self.assertEqual(self.checks_run(), 0, "a refused request must not run the judges")

    # A clean shard

    def test_clean_shard_merges(self):
        self.commit("U/a", {"a.txt": "unit\n", "new.txt": "new\n"})
        result = self.request("U/a")
        self.assertMerged(result)
        self.assertEqual(self.on_main("a.txt"), "unit\n")
        self.assertEqual(self.on_main("new.txt"), "new\n")
        self.assertEqual(self.checks_run(), 1)
        self.assertTrue(result["pushed"])
        self.assertTrue(result["shard_synced"])
        with open(self.push_log) as f:
            self.assertEqual(f.read(), "pushed\n")

    # Uncommitted files outside the unit's paths: judged, and they do not reach main

    def test_unstaged_change_elsewhere_is_judged_and_does_not_leak(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.write(self.shard, "other.txt", "another unit, not committed\n")
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main("a.txt"), "unit\n")
        self.assertEqual(self.on_main("other.txt"), "base\n")
        with open(os.path.join(self.shard, "other.txt")) as f:
            self.assertEqual(f.read(), "another unit, not committed\n")
        self.assertEqual(self.checks_run(), 1)

    def test_staged_change_elsewhere_is_judged_and_does_not_leak(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.write(self.shard, "other.txt", "staged\n")
        self.write(self.shard, "staged-new.txt", "staged\n")
        self.git(self.shard, "add", "--", "other.txt", "staged-new.txt")
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main("other.txt"), "base\n")
        self.assertIsNone(self.on_main("staged-new.txt"))
        self.assertEqual(self.git(self.shard, "diff", "--cached", "--name-only").split(), ["other.txt", "staged-new.txt"])

    def test_untracked_and_deleted_files_elsewhere_are_judged_and_do_not_leak(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.write(self.shard, "untracked.txt", "new work of another unit\n")
        os.remove(os.path.join(self.shard, "b.txt"))
        self.assertMerged(self.request("U/a"))
        self.assertIsNone(self.on_main("untracked.txt"))
        self.assertEqual(self.on_main("b.txt"), "base\n")

    def test_names_that_only_share_a_prefix_do_not_overlap(self):
        self.commit("U/a", {"a.txt": "unit\n", "dir/inner.txt": "unit\n"})
        self.write(self.shard, "a.txt.bak", "x\n")
        self.write(self.shard, "a", "x\n")
        self.write(self.shard, "dir2/inner.txt", "x\n")
        self.write(self.shard, "dir/inner.txt2", "x\n")
        self.write(self.shard, "dir/other.txt", "x\n")
        self.assertMerged(self.request("U/a"))

    def test_ignored_file_on_a_touched_path_does_not_refuse(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.write(self.shard, "ignored.txt", "x\n")
        self.assertMerged(self.request("U/a"))

    def test_two_units_in_one_shard_the_cycle_4_case(self):
        self.commit("U/a", {"a.txt": "unit a\n"})
        self.commit("U/b", {"b.txt": "unit b\n"})
        self.write(self.shard, "b.txt", "unit b, fix not committed yet\n")
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main("a.txt"), "unit a\n")
        self.assertEqual(self.on_main("b.txt"), "base\n")
        before = self.main_sha()
        result = self.request("U/b")
        self.assertLost(result, before)
        self.assertEqual(result["detail"], "b.txt")
        self.assertEqual(self.checks_run(), 1)
        self.git(self.shard, "add", "--", "b.txt")
        self.commit("U/b", {"b.txt": "unit b, fixed\n"})
        self.assertMerged(self.request("U/b"))
        self.assertEqual(self.on_main("b.txt"), "unit b, fixed\n")

    # Uncommitted files on the unit's paths: refused before judging, reported as lost

    def test_unstaged_change_on_a_touched_path_is_refused(self):
        self.commit("U/a", {"a.txt": "unit\n", "b.txt": "unit\n"})
        self.write(self.shard, "a.txt", "later, not committed\n")
        self.write(self.shard, "other.txt", "elsewhere\n")
        before = self.main_sha()
        self.assertRefusedForOverlap(self.request("U/a"), before, ["a.txt"])
        self.assertEqual(self.on_main("a.txt"), "base\n")
        self.assertFalse(os.path.exists(self.push_log))

    def test_staged_change_on_a_touched_path_is_refused(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.write(self.shard, "a.txt", "staged\n")
        self.git(self.shard, "add", "--", "a.txt")
        self.assertRefusedForOverlap(self.request("U/a"), self.main_sha(), ["a.txt"])

    def test_deletion_of_a_touched_path_is_refused(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        os.remove(os.path.join(self.shard, "a.txt"))
        self.assertRefusedForOverlap(self.request("U/a"), self.main_sha(), ["a.txt"])

    def test_untracked_file_where_the_unit_removed_one_is_refused(self):
        self.commit("U/a", {}, removed=["a.txt"])
        self.write(self.shard, "a.txt", "back again, not committed\n")
        self.assertRefusedForOverlap(self.request("U/a"), self.main_sha(), ["a.txt"])

    def test_untracked_file_below_a_removed_file_is_refused(self):
        self.commit("U/a", {}, removed=["a.txt"])
        self.write(self.shard, "a.txt/child.txt", "x\n")
        self.assertRefusedForOverlap(self.request("U/a"), self.main_sha(), ["a.txt/child.txt"])

    def test_untracked_file_where_the_unit_removed_a_directory_is_refused(self):
        self.commit("U/a", {}, removed=["dir/inner.txt"])
        self.write(self.shard, "dir", "now a file\n")
        self.assertRefusedForOverlap(self.request("U/a"), self.main_sha(), ["dir"])

    def test_path_touched_and_restored_within_the_unit_still_counts(self):
        self.commit("U/a", {"a.txt": "unit\n", "b.txt": "unit\n"})
        self.commit("U/a", {"a.txt": "base\n"})
        self.write(self.shard, "a.txt", "not committed\n")
        self.assertRefusedForOverlap(self.request("U/a"), self.main_sha(), ["a.txt"])

    def test_rename_source_recreated_is_refused(self):
        os.rename(os.path.join(self.shard, "a.txt"), os.path.join(self.shard, "moved.txt"))
        self.git(self.shard, "add", "--", "moved.txt")
        self.git(self.shard, "rm", "-q", "--cached", "--", "a.txt")
        self.git(self.shard, "commit", "-q", "-m", "[M1][x] rename (item: U/a)", "--", "a.txt", "moved.txt")
        self.write(self.shard, "a.txt", "recreated, not committed\n")
        self.assertRefusedForOverlap(self.request("U/a"), self.main_sha(), ["a.txt"])

    def test_staged_rename_onto_a_touched_path_is_refused(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.git(self.shard, "mv", "other.txt", "elsewhere.txt")
        self.assertMerged(self.request("U/a"))
        self.commit("U/b", {"b.txt": "unit\n"})
        self.git(self.shard, "mv", "-f", "elsewhere.txt", "b.txt")
        before = self.main_sha()
        result = self.request("U/b")
        self.assertLost(result, before)
        self.assertEqual(result["detail"], "b.txt")

    def test_unusual_file_names_are_compared_exactly(self):
        names = ["with space.txt", "tab\there.txt", "line\nbreak.txt", "quote\".txt", "café.txt"]
        self.commit("U/a", {name: "unit\n" for name in names})
        self.write(self.shard, "with", "x\n")
        self.write(self.shard, "space.txt", "x\n")
        self.assertMerged(self.request("U/a"))
        for name in names:
            self.assertEqual(self.on_main(name), "unit\n")
        for name in names:
            with self.subTest(name=name):
                self.commit("U/n", {name: "again %r\n" % name})
                self.write(self.shard, name, "not committed\n")
                before = self.main_sha()
                result = self.request("U/n")
                self.assertLost(result, before)
                self.assertEqual(result["detail"], name)
                self.git(self.shard, "checkout", "-q", "--", name)
                self.assertMerged(self.request("U/n"))

    # Commits of the shard that name no unit (ADR-0015)

    def test_item_line_outside_the_last_paragraph_the_cycle_6_case(self):
        self.commit_as(UNIT_A, {"a.txt": "unit\n"})
        fix = self.commit_as("[M1][x] Fix\n\nBody.\n\nItem: U/a\n\n" + CO + "\n", {"a.txt": "unit, fixed\n", "b.txt": "fixed too\n"})
        self.assertEqual(len(self.listed("U/a")), 1, "git reads no trailer from the fixer's message")
        before = self.main_sha()
        self.assertRefusedForCommits(self.request("U/a"), before, [(fix, ["a.txt"])])
        self.assertEqual(self.on_main("a.txt"), "base\n")
        # The way out the refusal names: revert the commit, and commit the change again under the trailer.
        self.git(self.shard, "revert", "--no-edit", fix)
        self.commit_as("[M1][x] Fix\n\nBody.\n\nItem: U/a\n" + CO + "\n", {"a.txt": "unit, fixed\n", "b.txt": "fixed too\n"})
        result = self.request("U/a")
        self.assertMerged(result)
        self.assertEqual(result["commits"], 2)
        self.assertEqual(self.on_main("a.txt"), "unit, fixed\n")
        self.assertEqual(self.on_main("b.txt"), "fixed too\n")

    def test_commit_without_any_trailer_on_a_touched_path_is_refused(self):
        self.commit_as(UNIT_A, {"a.txt": "unit\n", "dir/inner.txt": "unit\n"})
        first = self.commit_as("[M1][x] Stray\n\nBody.\n", {"dir/inner.txt": "stray\n", "other.txt": "stray\n"})
        second = self.commit_as("no form at all", {"a.txt": "stray\n", "dir/inner.txt": "stray again\n"})
        self.assertRefusedForCommits(self.request("U/a"), self.main_sha(), [(first, ["dir/inner.txt"]), (second, ["a.txt", "dir/inner.txt"])])

    def test_commit_without_a_trailer_made_before_the_unit_is_refused(self):
        stray = self.commit_as("[M1][x] Stray\n\nBody.\n", {"a.txt": "stray\n"})
        self.commit_as(UNIT_A, {"a.txt": "stray\nunit\n"})
        self.assertRefusedForCommits(self.request("U/a"), self.main_sha(), [(stray, ["a.txt"])])

    def test_commit_without_a_trailer_inside_a_removed_directory_is_refused(self):
        self.clock = 1700000000
        self.git(self.shard, "rm", "-q", "-r", "--", "dir")
        self.write(self.shard, "dir", "now a file\n")
        self.git(self.shard, "add", "--", "dir")
        self.git(self.shard, "commit", "-q", "-m", "[M1][x] Replace\n\nBody.\n\nItem: U/a", "--", "dir")
        self.git(self.shard, "rm", "-q", "--", "dir")
        self.git(self.shard, "commit", "-q", "-m", "[M1][x] Remove\n\nBody.\n\nItem: U/b", "--", "dir")
        stray = self.commit_as("[M1][x] Stray\n\nBody.\n", {"dir/inner.txt": "stray\n"})
        self.assertRefusedForCommits(self.request("U/a"), self.main_sha(), [(stray, ["dir/inner.txt"])])

    def test_commit_without_a_trailer_elsewhere_is_judged_and_does_not_leak(self):
        self.commit_as(UNIT_A, {"a.txt": "unit\n"})
        self.commit_as("[M1][x] Fix\n\nBody.\n\nItem: U/b\n\n" + CO + "\n", {"other.txt": "stray\n", "a.txt.bak": "stray\n"})
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main("a.txt"), "unit\n")
        self.assertEqual(self.on_main("other.txt"), "base\n")
        self.assertIsNone(self.on_main("a.txt.bak"))

    def test_unit_whose_only_commit_has_the_line_outside_the_last_paragraph_is_lost_and_named(self):
        fix = self.commit_as("[M1][x] Fix\n\nBody.\n\nItem: U/a\n\n" + CO + "\n", {"a.txt": "fixed\n"})
        self.commit_as("[M1][x] Other\n\nBody.\n\nItem: U/ab\n\n" + CO + "\n", {"b.txt": "x\n"})
        result = self.request("U/a")
        self.assertLost(result, self.main_sha())
        self.assertIn('no commits with the trailer "Item: U/a"', result["reason"])
        self.assertEqual(result["detail"].split("\n"), [fix[:12] + " holds the line outside the last paragraph of its message, where git reads no trailer"])
        self.assertEqual(self.checks_run(), 0)

    def test_messages_that_name_no_single_unit_are_never_replayed(self):
        # Each of these is on a path of U/a, is listed by harness/item under no unit, and refuses U/a.
        messages = {
            "two Item trailers": "[M1][x] Two\n\nBody.\n\nItem: U/a\nItem: U/b\n",
            "the same trailer twice": "[M1][x] Twice\n\nBody.\n\nItem: U/a\nItem: U/a\n",
            "a folded value": "[M1][x] Folded\n\nBody.\n\nItem: U/a\n  U/b\n",
            "a value that is no id": "[M1][x] Words\n\nBody.\n\nItem: U/a and more\n",
            "an empty value": "[M1][x] Empty\n\nBody.\n\nItem:\n" + CO + "\n",
            "a trailer and a different tag": "[M1][x] Both (item: U/b)\n\nBody.\n\nItem: U/a\n",
            "the trailer in a paragraph with prose": "[M1][x] Prose\n\nBody.\n\nprose\nmore prose\nItem: U/a\n",
        }
        self.commit_as(UNIT_A, {"a.txt": "unit\n"})
        strays = []
        for count, (what, message) in enumerate(messages.items()):
            with self.subTest(what=what):
                strays.append((self.commit_as(message, {"a.txt": "stray %d\n" % count}), ["a.txt"]))
                self.assertEqual(len(self.listed("U/a")), 1)
                self.assertEqual(self.listed("U/b"), [])
                self.assertRefusedForCommits(self.request("U/a"), self.main_sha(), strays)
        result = self.request("U/b")
        self.assertLost(result, self.main_sha())
        self.assertIn("no commits", result["reason"])

    def test_separator_character_in_a_subject_blocks_no_unit(self):
        # A subject may hold any byte but NUL; the commit stays in its unit and other units are judged.
        sep = self.commit_as("[M1][x] Sep \x1f here\n\nBody.\n\nItem: U/sep\n", {"b.txt": "sep\n"})
        legacy = self.commit_as("[M1][x] Old \x1f form (item: U/sep)\n\nBody.\n", {"b.txt": "sep two\n"})
        self.commit_as(UNIT_A, {"a.txt": "unit\n"})
        self.assertEqual(self.listed("U/sep"), [sep, legacy])
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main("b.txt"), "base\n")
        result = self.request("U/sep")
        self.assertMerged(result)
        self.assertEqual(result["commits"], 2)
        self.assertEqual(self.on_main("b.txt"), "sep two\n")

    def test_separator_character_in_an_item_value_names_no_unit(self):
        self.commit_as(UNIT_A, {"a.txt": "unit\n"})
        strays = []
        for count, value in enumerate(["U/a\x1fU/b", "U/a\x1f", "\x1fU/a", "U/a\rU/b"]):
            with self.subTest(value=value):
                strays.append((self.commit_as("[M1][x] Stray %d\n\nBody.\n\nItem: %s\n" % (count, value), {"a.txt": "stray %d\n" % count}), ["a.txt"]))
                self.assertEqual(len(self.listed("U/a")), 1)
                self.assertEqual(self.listed("U/b"), [])
                self.assertRefusedForCommits(self.request("U/a"), self.main_sha(), strays)

    def test_readable_forms_are_replayed_and_agree_with_harness_item(self):
        self.commit_as(UNIT_A, {"a.txt": "one\n"})
        self.commit_as("[M1][x] Two\n\nBody.\n\n" + CO + "\nItem: U/a\n", {"a.txt": "two\n"})
        self.commit_as("[M1][x] Three (item: U/a)\n\nBody.\n\nItem: U/a\n", {"a.txt": "three\n"})
        self.commit("U/a", {"a.txt": "four\n"})
        self.commit_as("[M1][x] Five\n\nBody.\n\nItem: U/a\n# kept by git commit -F\n" + CO + "\n", {"a.txt": "five\n"})
        self.commit_as("[M1][x] Other\n\nBody.\n\nItem: U/ab\n", {"b.txt": "other\n"})
        self.assertEqual(len(self.listed("U/a")), 5)
        result = self.request("U/a")
        self.assertMerged(result)
        self.assertEqual(result["commits"], 5)
        self.assertEqual(self.on_main("a.txt"), "five\n")
        self.assertEqual(self.on_main("b.txt"), "base\n")

    def test_reverted_commit_without_a_trailer_does_not_refuse(self):
        stray = self.commit_as("[M1][x] Stray\n\nBody.\n\nItem: U/a\n\n" + CO + "\n", {"a.txt": "stray\n", "b.txt": "stray\n"})
        self.commit_as("[M1][x] Between\n\nBody.\n\nItem: U/b\n", {"b.txt": "stray\n", "other.txt": "between\n"})
        self.git(self.shard, "revert", "--no-edit", stray)
        self.commit_as(UNIT_A, {"a.txt": "unit\n"})
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main("a.txt"), "unit\n")

    def test_revert_that_is_not_exact_still_refuses(self):
        stray = self.commit_as("[M1][x] Stray\n\nBody.\n", {"a.txt": "stray\n"})
        inexact = self.commit_as('Revert "Stray"\n\nThis reverts commit %s.\n' % stray, {"a.txt": "base\nand more\n"})
        self.commit_as(UNIT_A, {"a.txt": "base\nand more\nunit\n"})
        self.assertRefusedForCommits(self.request("U/a"), self.main_sha(), [(stray, ["a.txt"]), (inexact, ["a.txt"])])

    def test_revert_of_a_revert_still_refuses(self):
        stray = self.commit_as("[M1][x] Stray\n\nBody.\n", {"a.txt": "stray\n"})
        self.git(self.shard, "revert", "--no-edit", stray)
        self.git(self.shard, "revert", "--no-edit", "HEAD")
        again = self.git(self.shard, "rev-parse", "HEAD").strip()
        self.commit_as(UNIT_A, {"a.txt": "stray\nunit\n"})
        self.assertRefusedForCommits(self.request("U/a"), self.main_sha(), [(again, ["a.txt"])])

    def test_revert_without_a_trailer_of_another_unit_s_commit_refuses(self):
        other = self.commit_as("[M1][x] Other\n\nBody.\n\nItem: U/b\n", {"a.txt": "other\n"})
        self.git(self.shard, "revert", "--no-edit", other)
        revert = self.git(self.shard, "rev-parse", "HEAD").strip()
        self.commit_as(UNIT_A, {"a.txt": "unit\n"})
        self.assertRefusedForCommits(self.request("U/a"), self.main_sha(), [(revert, ["a.txt"])])

    def test_revert_that_names_a_commit_outside_the_shard_refuses(self):
        base = self.main_sha()
        stray = self.commit_as("Revert\n\nThis reverts commit %s.\n" % base, {"a.txt": "stray\n"})
        missing = self.commit_as("Revert\n\nThis reverts commit %s.\n" % ("0" * 40), {"a.txt": "stray 2\n"})
        self.commit_as(UNIT_A, {"a.txt": "unit\n"})
        self.assertRefusedForCommits(self.request("U/a"), self.main_sha(), [(stray, ["a.txt"]), (missing, ["a.txt"])])

    def test_commit_of_main_without_a_trailer_does_not_refuse(self):
        self.commit_as("[M1][docs] Record\n\nBody.\n", {"a.txt": "supervisor\n"}, top=self.root)
        self.git(self.shard, "merge", "-q", "--no-edit", "main")
        self.commit_as(UNIT_A, {"a.txt": "supervisor\nunit\n"})
        self.assertMerged(self.request("U/a"))
        self.assertEqual(self.on_main("a.txt"), "supervisor\nunit\n")

    def test_merged_unit_s_commits_left_in_the_shard_do_not_refuse(self):
        self.commit("U/a", {"a.txt": "unit a\n"})
        self.assertMerged(self.request("U/a"))
        self.commit_as("[M1][x] Next\n\nBody.\n\nItem: U/b\n", {"a.txt": "unit b\n"})
        self.assertMerged(self.request("U/b"))
        self.assertEqual(self.on_main("a.txt"), "unit b\n")

    # Other refusals before judging are lost

    def test_no_commits_is_lost(self):
        before = self.main_sha()
        self.assertLost(self.request("U/none"), before)
        self.assertEqual(self.checks_run(), 0)

    def test_already_merged_unit_is_lost_not_failed(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.assertMerged(self.request("U/a"))
        self.assertLost(self.request("U/a"), self.main_sha())

    def test_root_not_on_main_is_lost(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        before = self.main_sha()
        self.git(self.root, "checkout", "-q", "--detach", "main")
        result = self.request("U/a")
        self.assertLost(result, before)
        self.assertIn("root worktree is not on main", result["reason"])
        self.assertEqual(self.checks_run(), 0)

    def test_dirty_merge_queue_worktree_is_lost(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.assertMerged(self.request("U/a"))
        self.write(os.path.join(self.root, ".worktrees", "merge-queue"), "other.txt", "left behind\n")
        self.commit("U/b", {"b.txt": "unit\n"})
        before = self.main_sha()
        result = self.request("U/b")
        self.assertLost(result, before)
        self.assertIn("merge-queue worktree", result["reason"])
        self.assertEqual(self.checks_run(), 1)

    def test_main_that_cannot_be_fast_forwarded_is_lost(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.write(self.root, "a.txt", "uncommitted in the root\n")
        before = self.main_sha()
        result = self.request("U/a")
        self.assertLost(result, before)
        self.assertIn("could not be fast-forwarded", result["reason"])
        self.assertEqual(self.checks_run(), 1)

    def test_area_without_a_comparator_is_lost(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        before = self.main_sha()
        result = self.request("U/a", extra=["--area", "Foundation/Data"])
        self.assertLost(result, before)
        self.assertIn("tools/conform", result["reason"])

    # Failures decided by a judge are sendback

    def test_failing_make_check_is_sendback(self):
        self.commit("U/a", {"FAIL_CHECK": "x\n"})
        before = self.main_sha()
        result = self.request("U/a")
        self.assertSendback(result, before)
        self.assertIn("make check failed", result["reason"])
        self.assertEqual(self.checks_run(), 1)
        self.assertFalse(os.path.exists(self.push_log))

    def test_failing_make_check_is_sendback_with_a_dirty_shard(self):
        self.commit("U/a", {"FAIL_CHECK": "x\n"})
        self.write(self.shard, "other.txt", "not committed\n")
        self.assertSendback(self.request("U/a"), self.main_sha())

    def test_uncommitted_file_cannot_change_the_verdict(self):
        # The judges see only the replayed commits: an uncommitted FAIL_CHECK in the shard neither
        # fails a good unit nor is carried to main.
        self.commit("U/a", {"a.txt": "unit\n"})
        self.write(self.shard, "FAIL_CHECK", "x\n")
        self.assertMerged(self.request("U/a"))
        self.assertIsNone(self.on_main("FAIL_CHECK"))

    def test_unit_that_depends_on_another_unit_is_not_judged(self):
        self.commit("U/a", {"a.txt": "one\n"})
        self.commit("U/b", {"a.txt": "two\n"})
        before = self.main_sha()
        result = self.request("U/b")
        self.assertLost(result, before)
        self.assertIn("do not apply to main on their own", result["reason"])
        self.assertEqual(self.checks_run(), 0)

    def test_critical_path_with_one_reviewer_merges(self):
        self.commit("U/a", {"crit/core.txt": "unit\n"})
        self.assertMerged(self.request("U/a", reviewers=1))

    def test_commits_that_cancel_out_are_sendback(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.commit("U/a", {"a.txt": "base\n"})
        self.assertSendback(self.request("U/a"), self.main_sha())

    # Reporting

    def test_merge_log_records_the_status(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.write(self.shard, "a.txt", "not committed\n")
        self.request("U/a")
        self.git(self.shard, "checkout", "-q", "--", "a.txt")
        self.request("U/a")
        self.commit("U/b", {"FAIL_CHECK": "x\n"})
        self.request("U/b")
        with open(os.path.join(self.root, "harness", "state", "merge-log.jsonl")) as f:
            entries = [json.loads(line) for line in f]
        self.assertEqual([(e["item"], e["status"], e["judged"], e["merged"]) for e in entries],
                         [("U/a", "lost", False, False), ("U/a", "merged", True, True), ("U/b", "sendback", True, False)])

    def test_plain_output_names_the_three_outcomes(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.write(self.shard, "a.txt", "not committed\n")
        proc = self.request("U/a", json_output=False)
        self.assertEqual(proc.returncode, 1)
        self.assertTrue(proc.stdout.startswith("merge-request: U/a LOST: " + LOST_PREFIX), proc.stdout)
        self.assertIn("\na.txt\n", proc.stdout)
        self.git(self.shard, "checkout", "-q", "--", "a.txt")
        proc = self.request("U/a", json_output=False)
        self.assertEqual(proc.returncode, 0)
        self.assertTrue(proc.stdout.startswith("merge-request: U/a MERGED: "), proc.stdout)
        self.commit("U/b", {"FAIL_CHECK": "x\n"})
        proc = self.request("U/b", json_output=False)
        self.assertEqual(proc.returncode, 1)
        self.assertTrue(proc.stdout.startswith("merge-request: U/b REJECTED: make check failed"), proc.stdout)

    def test_usage_errors_exit_2(self):
        proc = self.request("bad id", json_output=False)
        self.assertEqual(proc.returncode, 2)
        proc = subprocess.run([sys.executable, SCRIPT, "--item", "U/a", "--reviewers", "1"], cwd=self.root,
                              env=self.env, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 2)


class BaselineGateTest(unittest.TestCase):
    """--baseline (PROMPT_AMENDMENTS.md item 24). The repository's tools/conform is a stand-in that
    appends its arguments to $CONFORM_LOG, prints a line, and exits with the status written in the
    file GATE_STATUS of the tree it runs in, or with 0 when there is none. Asked to --record, it
    writes the record of a tree without probes, as the comparator writes it after a gate that
    passed (test_ratchet_on_main.py runs the real comparator there)."""

    CONFORM = ("#!/bin/sh\necho \"$*\" >> \"$CONFORM_LOG\"\necho \"conform stand-in: $*\"\n"
               "if [ -e GATE_STATUS ]; then exit \"$(cat GATE_STATUS)\"; fi\n"
               "case \" $* \" in *\" --record \"*)\n"
               "  mkdir -p %(held)s && : > %(public)s && : > %(held)s/PASSING.txt && echo '{\"modules\": {}}' > conformance/STATUS.json ;;\n"
               "esac\n" % {"public": "conformance/PASSING.txt", "held": "/".join(("conformance", "goldens", "_holdout"))})
    RECORD = "--record --holdout"

    # The repository and the helpers of MergeRequestTest, without running its tests a second time.
    git, write, commit, request = MergeRequestTest.git, MergeRequestTest.write, MergeRequestTest.commit, MergeRequestTest.request
    main_sha, on_main, checks_run = MergeRequestTest.main_sha, MergeRequestTest.on_main, MergeRequestTest.checks_run
    assertMerged, assertSendback, assertLost = MergeRequestTest.assertMerged, MergeRequestTest.assertSendback, MergeRequestTest.assertLost

    def setUp(self):
        MergeRequestTest.setUp(self)
        self.conform_log = os.path.join(os.path.dirname(self.root), "conform.log")
        self.env["CONFORM_LOG"] = self.conform_log
        self.write(self.root, "tools/conform", self.CONFORM)
        os.chmod(os.path.join(self.root, "tools/conform"), 0o755)
        with open(os.path.join(os.path.dirname(os.path.dirname(SCRIPT)), "tools", "readme-status")) as f:
            self.write(self.root, "tools/readme-status", f.read())
        os.chmod(os.path.join(self.root, "tools/readme-status"), 0o755)
        self.write(self.root, "PROGRESS.md", "Current milestone: M1\nCompleted milestones: M0\n")
        self.write(self.root, "README.md", "<!-- status:begin (generated by tools/readme-status) -->\n<!-- status:end -->\n")
        self.git(self.root, "add", "--", "tools/conform", "tools/readme-status", "PROGRESS.md", "README.md")
        self.git(self.root, "commit", "-q", "-m", "comparator stand-in")
        self.git(self.shard, "merge", "-q", "--ff-only", "main")

    def gates_run(self):
        if not os.path.exists(self.conform_log):
            return []
        with open(self.conform_log) as f:
            return f.read().splitlines()

    def test_baseline_passes_the_flag_to_the_gate(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        result = self.request("U/a", extra=["--area", "Foundation/IndexSet", "--baseline"])
        self.assertMerged(result)
        self.assertEqual(self.gates_run(), ["--gate --holdout --baseline --filter Foundation/IndexSet", self.RECORD])
        self.assertEqual((result["area"], result["baseline"]), ("Foundation/IndexSet", True))
        self.assertEqual(self.on_main("a.txt"), "unit\n")

    def test_the_gate_without_baseline_is_the_one_it_was(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        result = self.request("U/a", extra=["--area", "Foundation/IndexSet"])
        self.assertMerged(result)
        self.assertEqual(self.gates_run(), ["--gate --holdout --filter Foundation/IndexSet", self.RECORD])
        self.assertIs(result["baseline"], False)

    def test_a_unit_without_an_area_runs_no_gate(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        result = self.request("U/a")
        self.assertMerged(result)
        self.assertEqual(self.gates_run(), [])
        self.assertIs(result["baseline"], False)

    def sent_back_by_gate_status(self, status):
        self.commit("U/a", {"GATE_STATUS": "%d\n" % status})
        before = self.main_sha()
        result = self.request("U/a", extra=["--area", "Foundation/IndexSet", "--baseline"])
        self.assertSendback(result, before)
        self.assertEqual(result["reason"], "the baseline conformance gate failed for Foundation/IndexSet")
        self.assertIn("conform stand-in: --gate --holdout --baseline --filter Foundation/IndexSet", result["detail"])
        self.assertIsNone(self.on_main("GATE_STATUS"))
        self.assertEqual(self.gates_run(), ["--gate --holdout --baseline --filter Foundation/IndexSet"])
        self.assertEqual(self.checks_run(), 1)
        self.assertFalse(os.path.exists(self.push_log))

    def test_a_closed_baseline_gate_is_sendback(self):
        self.sent_back_by_gate_status(1)

    def not_judged_by_gate_status(self, status, baseline=True):
        """A gate that ends with anything but 0 or 1 judged no probe (the exit codes of tools/conform):
        the unit is lost, not failed, so it is neither reverted nor counted (PROMPT_AMENDMENTS.md item 17)."""
        flags = "--gate --holdout %s--filter Foundation/IndexSet" % ("--baseline " if baseline else "")
        self.commit("U/a", {"GATE_STATUS": "%d\n" % status})
        before = self.main_sha()
        result = self.request("U/a", extra=["--area", "Foundation/IndexSet"] + (["--baseline"] if baseline else []))
        self.assertLost(result, before)
        self.assertIs(result["judged"], False)
        self.assertEqual(result["status"], "lost")
        self.assertIn("the %sconformance gate gave no verdict for Foundation/IndexSet" % ("baseline " if baseline else ""), result["reason"])
        self.assertIn("exited with status %d " % status, result["reason"])
        self.assertIn("conform stand-in: " + flags, result["detail"])
        self.assertIsNone(self.on_main("GATE_STATUS"))
        self.assertEqual(self.gates_run(), [flags])
        self.assertEqual(self.checks_run(), 1)
        self.assertFalse(os.path.exists(self.push_log))

    def test_a_baseline_gate_that_conform_refuses_is_lost_not_sendback(self):
        # Exit code 2 of tools/conform: among others, the module has a target in Package.swift.
        self.not_judged_by_gate_status(2)

    def test_a_baseline_gate_whose_probes_could_not_run_is_lost_not_sendback(self):
        self.not_judged_by_gate_status(3)

    def test_a_gate_that_ends_with_any_other_status_is_lost(self):
        for status in (4, 127, 137):
            with self.subTest(status=status):
                self.setUp()
                self.not_judged_by_gate_status(status)

    def test_a_gate_without_baseline_that_judged_nothing_is_lost_too(self):
        self.not_judged_by_gate_status(2, baseline=False)
        self.setUp()
        self.not_judged_by_gate_status(3, baseline=False)

    def test_a_closed_gate_without_baseline_keeps_its_reason(self):
        self.commit("U/a", {"GATE_STATUS": "1\n"})
        result = self.request("U/a", extra=["--area", "Foundation/IndexSet"])
        self.assertSendback(result, self.main_sha())
        self.assertEqual(result["reason"], "the conformance gate failed for Foundation/IndexSet")

    def test_baseline_without_an_area_is_a_usage_error_and_judges_nothing(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        before = self.main_sha()
        proc = self.request("U/a", json_output=False, extra=["--baseline"])
        self.assertEqual(proc.returncode, 2)
        self.assertIn("--baseline names the gate of an area", proc.stderr)
        self.assertEqual(self.main_sha(), before)
        self.assertEqual((self.checks_run(), self.gates_run()), (0, []))

    def test_merge_log_records_which_gate_judged(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        self.request("U/a", extra=["--area", "Foundation/IndexSet", "--baseline"])
        self.commit("U/b", {"b.txt": "unit\n"})
        self.request("U/b", extra=["--area", "Foundation/Data"])
        with open(os.path.join(self.root, "harness", "state", "merge-log.jsonl")) as f:
            entries = [json.loads(line) for line in f]
        self.assertEqual([(e["item"], e["area"], e["baseline"], e["status"]) for e in entries],
                         [("U/a", "Foundation/IndexSet", True, "merged"), ("U/b", "Foundation/Data", False, "merged")])


class RetractionTest(unittest.TestCase):
    """--retract-chance-passes <n> (ADR-0056 (b)). The repository's tools/conform is a stand-in that
    appends its arguments to $CONFORM_LOG; asked to retract, it exits with the status in the file
    RETRACT_STATUS of the tree it runs in when there is one, and otherwise drops the line "M/A/chance"
    from conformance/PASSING.txt and writes STATUS.json, as the comparator does. `make check` fails
    while the tree's list still holds that line, as the ratchet does for a listed probe that fails,
    and while the status block of README.md disagrees with STATUS.json, as tools/readme-check does."""

    CONFORM = ("#!/bin/sh\necho \"$*\" >> \"$CONFORM_LOG\"\n"
               "case \" $* \" in *\" --retract-chance-passes \"*)\n"
               "  if [ -e RETRACT_STATUS ]; then echo refused; exit \"$(cat RETRACT_STATUS)\"; fi\n"
               "  if [ -e RETRACT_STRAY ]; then echo x > stray.txt; fi\n"
               "  grep -v '^M/A/chance$' conformance/PASSING.txt > conformance/PASSING.new; mv conformance/PASSING.new conformance/PASSING.txt\n"
               "  echo '%s' > conformance/STATUS.json ;;\n"
               "esac\n")
    MAKEFILE = ("check:\n\t@echo ran >> \"$$CHECK_LOG\"\n\t@test ! -e FAIL_CHECK\n\t@! grep -q '^M/A/chance$$' conformance/PASSING.txt\n"
                "\t@tools/readme-status --check\n")
    STATUS_BEFORE = '{"modules": {"M": {"total": 2, "pass": 2}}}\n'
    STATUS_AFTER = '{"modules": {"M": {"total": 2, "pass": 1}}}'
    CONFORM = CONFORM % STATUS_AFTER

    git, write, commit, request = MergeRequestTest.git, MergeRequestTest.write, MergeRequestTest.commit, MergeRequestTest.request
    main_sha, on_main, checks_run = MergeRequestTest.main_sha, MergeRequestTest.on_main, MergeRequestTest.checks_run
    assertMerged, assertSendback, assertLost = MergeRequestTest.assertMerged, MergeRequestTest.assertSendback, MergeRequestTest.assertLost
    gates_run = BaselineGateTest.gates_run

    def setUp(self):
        MergeRequestTest.setUp(self)
        self.conform_log = os.path.join(os.path.dirname(self.root), "conform.log")
        self.env["CONFORM_LOG"] = self.conform_log
        self.write(self.root, "tools/conform", self.CONFORM)
        os.chmod(os.path.join(self.root, "tools/conform"), 0o755)
        self.write(self.root, "Makefile", self.MAKEFILE)
        self.write(self.root, "PROGRESS.md", "Current milestone: M4\nCompleted milestones: M0\n")
        self.write(self.root, "conformance/PASSING.txt", "M/A/chance\nM/A/steady\n")
        self.write(self.root, "conformance/STATUS.json", self.STATUS_BEFORE)
        with open(os.path.join(os.path.dirname(os.path.dirname(SCRIPT)), "tools", "readme-status")) as f:
            self.write(self.root, "tools/readme-status", f.read())
        os.chmod(os.path.join(self.root, "tools/readme-status"), 0o755)
        self.write(self.root, "README.md", "# R\n\n<!-- status:begin (generated by tools/readme-status) -->\n<!-- status:end -->\n")
        subprocess.run([os.path.join(self.root, "tools", "readme-status")], cwd=self.root, check=True, capture_output=True)
        self.git(self.root, "add", "--", "tools", "Makefile", "PROGRESS.md", "README.md", "conformance")
        self.git(self.root, "commit", "-q", "-m", "comparator stand-in")
        self.git(self.shard, "merge", "-q", "--ff-only", "main")

    def test_without_the_flag_nothing_is_retracted_and_the_listed_chance_pass_sends_the_unit_back(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        before = self.main_sha()
        result = self.request("U/a")
        self.assertSendback(result, before)
        self.assertEqual(self.gates_run(), [])
        self.assertNotIn("retracted", result)

    def test_the_flag_runs_the_comparator_before_make_check_and_commits_what_it_wrote(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        result = self.request("U/a", extra=["--retract-chance-passes", "56"])
        self.assertMerged(result)
        self.assertEqual(self.gates_run(), ["--retract-chance-passes --holdout --adr 56"])
        self.assertIs(result["retracted"], True)
        self.assertEqual(result["retract_adr"], 56)
        self.assertEqual(self.on_main("conformance/PASSING.txt"), "M/A/steady\n")
        self.assertEqual(self.on_main("a.txt"), "unit\n")
        message = self.git(self.root, "log", "-1", "--format=%B", "main")
        self.assertTrue(message.startswith("[M4][conformance] Retract chance passes under ADR-0056\n\n"), message)
        self.assertIn("U/a", message)
        self.assertNotIn("Item:", message)
        files = self.git(self.root, "show", "--name-only", "--format=", "main").split()
        self.assertEqual(sorted(files), ["README.md", "conformance/PASSING.txt", "conformance/STATUS.json"])
        self.assertIn("| M | 2 | 1 | 50.0% |", self.on_main("README.md"))
        self.assertIn("README.md", message)

    def test_an_untracked_file_left_in_the_queue_s_worktree_before_the_run_is_not_the_comparator_s(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        mq = os.path.join(self.root, ".worktrees", "merge-queue")
        self.git(self.root, "worktree", "add", "-q", "--detach", mq, "main")
        self.write(mq, "left-behind.txt", "x\n")
        result = self.request("U/a", extra=["--retract-chance-passes", "56"])
        self.assertMerged(result)
        self.assertIs(result["retracted"], True)
        self.assertEqual(self.on_main("conformance/PASSING.txt"), "M/A/steady\n")
        self.assertNotIn("left-behind.txt", self.git(self.root, "ls-tree", "-r", "--name-only", "main"))

    def test_a_comparator_that_rewrites_a_file_the_worktree_held_untracked_is_lost(self):
        self.commit("U/a", {"RETRACT_STRAY": "1\n"})
        mq = os.path.join(self.root, ".worktrees", "merge-queue")
        self.git(self.root, "worktree", "add", "-q", "--detach", mq, "main")
        self.write(mq, "stray.txt", "before\n")
        before = self.main_sha()
        result = self.request("U/a", extra=["--retract-chance-passes", "56"])
        self.assertLost(result, before)
        self.assertEqual(result["detail"], "stray.txt")
        self.assertEqual(self.checks_run(), 0)

    def test_a_retraction_that_writes_nothing_makes_no_commit(self):
        self.write(self.root, "conformance/PASSING.txt", "M/A/steady\n")
        self.write(self.root, "conformance/STATUS.json", self.STATUS_AFTER + "\n")
        subprocess.run([os.path.join(self.root, "tools", "readme-status")], cwd=self.root, check=True, capture_output=True)
        self.git(self.root, "commit", "-q", "-a", "-m", "nothing to retract")
        self.git(self.shard, "merge", "-q", "--ff-only", "main")
        self.commit("U/a", {"a.txt": "unit\n"})
        result = self.request("U/a", extra=["--retract-chance-passes", "56"])
        self.assertMerged(result)
        self.assertIs(result["retracted"], False)
        self.assertEqual(self.git(self.root, "log", "-1", "--format=%s", "main").strip(), "[M1][x] change %d (item: U/a)" % self.clock)

    def test_a_refusal_sends_the_unit_back_before_make_check(self):
        self.commit("U/a", {"RETRACT_STATUS": "1\n"})
        before = self.main_sha()
        result = self.request("U/a", extra=["--retract-chance-passes", "56"])
        self.assertSendback(result, before)
        self.assertIn("--retract-chance-passes --holdout --adr 56 refused", result["reason"])
        self.assertIn("refused", result["detail"])
        self.assertEqual(self.checks_run(), 0)
        self.assertEqual(self.on_main("conformance/PASSING.txt"), "M/A/chance\nM/A/steady\n")

    def test_any_other_status_is_lost(self):
        for status in (2, 3, 137):
            with self.subTest(status=status):
                self.setUp()
                self.commit("U/a", {"RETRACT_STATUS": "%d\n" % status})
                before = self.main_sha()
                result = self.request("U/a", extra=["--retract-chance-passes", "56"])
                self.assertLost(result, before)
                self.assertIn("exited with status %d" % status, result["reason"])
                self.assertEqual(self.checks_run(), 0)

    def test_a_comparator_that_writes_anything_else_is_lost(self):
        self.commit("U/a", {"RETRACT_STRAY": "1\n"})
        before = self.main_sha()
        result = self.request("U/a", extra=["--retract-chance-passes", "56"])
        self.assertLost(result, before)
        self.assertIn("changed files other than", result["reason"])
        self.assertEqual(result["detail"], "stray.txt")
        self.assertEqual(self.checks_run(), 0)

    def test_a_number_that_names_no_decision_is_a_usage_error(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        for value in ("0", "10000", "x"):
            with self.subTest(value=value):
                proc = self.request("U/a", json_output=False, extra=["--retract-chance-passes", value])
                self.assertEqual(proc.returncode, 2, proc.stderr)
        self.assertEqual((self.checks_run(), self.gates_run()), (0, []))


def load_tests(loader, tests, pattern):
    # The Makefile names this file; the tests of the commit-msg hook, which keeps the messages this
    # queue cannot read from being committed, run with it.
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import test_commit_msg
    import test_next_work
    tests.addTests(loader.loadTestsFromModule(test_commit_msg))
    # tools/next-work says which areas the --baseline of this queue is asked for.
    tests.addTests(loader.loadTestsFromModule(test_next_work))
    # harness/item revert undoes in the shard the unit this queue sent back.
    import test_item_revert
    tests.addTests(loader.loadTestsFromModule(test_item_revert))
    # What this queue commits on main after a gate that passed, with the real comparator.
    import test_ratchet_on_main
    tests.addTests(loader.loadTestsFromModule(test_ratchet_on_main))
    # The merge driver that lets this queue replay two units that append to one api-docs file.
    import test_api_docs_merge
    tests.addTests(loader.loadTestsFromModule(test_api_docs_merge))
    # What this queue runs of the judges for a unit, by the scope main's tools/check-scope gives it.
    import test_merge_scope
    tests.addTests(loader.loadTestsFromModule(test_merge_scope))
    # harness/long-run, which the judges this queue runs are waited for with.
    import test_long_run
    tests.addTests(loader.loadTestsFromModule(test_long_run))
    # That neither this queue nor the comparator lets a change past a regression case that fails.
    import test_regressions_gate
    tests.addTests(loader.loadTestsFromModule(test_regressions_gate))
    # tools/usage-log, whose record of the cycle this queue's merges are accounted in.
    import test_usage_log
    tests.addTests(loader.loadTestsFromModule(test_usage_log))
    # The daemon that runs this queue for each request in order, and the deterministic helper steps
    # (PROMPT_AMENDMENTS item 37).
    import test_merge_daemon
    tests.addTests(loader.loadTestsFromModule(test_merge_daemon))
    import test_step
    tests.addTests(loader.loadTestsFromModule(test_step))
    return tests


if __name__ == "__main__":
    unittest.main()
