#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of `harness/item revert`, run by `make check` through test_merge_request.py.

Each test builds a throwaway repository with a root worktree on main and a shard worktree on
shard-0, commits units in the shard as workers do, and runs the real script there.

What is tested is what the top of harness/item says of revert, which is what PROMPT_AMENDMENTS.md
item 13 (a unit that fails is reverted in the shard) and RULEBOOK R53 and R54 ask of it: a second run
never reverts the unit's own "Revert:" commits and never undoes a commit twice, a commit whose revert
was itself reverted is reverted anew, a commit whose
revert changes nothing is skipped and reported, and a revert that cannot be made leaves nothing in
progress and no file of another worker changed.
"""
import os
import stat
import subprocess
import tempfile
import unittest

ITEM = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "item")
IN_PROGRESS = ("REVERT_HEAD", "MERGE_HEAD", "CHERRY_PICK_HEAD", "AUTO_MERGE", "sequencer", "index.lock")


class ItemRevertTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.base = os.path.realpath(self.tmp.name)
        self.root = os.path.join(self.base, "repo")
        self.shard = os.path.join(self.root, ".worktrees", "shard-0")
        self.env = {
            "PATH": os.environ["PATH"], "HOME": self.base, "LC_ALL": "C.UTF-8",
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid",
        }
        os.makedirs(self.root)
        self.git(self.root, "init", "-q", "-b", "main")
        self.write(self.root, ".gitignore", ".worktrees/\n")
        for name in ("a.txt", "b.txt", "other.txt"):
            self.write(self.root, name, "base\n")
        self.git(self.root, "add", "--", ".gitignore", "a.txt", "b.txt", "other.txt")
        self.git(self.root, "commit", "-q", "-m", "base")
        self.git(self.root, "worktree", "add", "-q", "-b", "shard-0", self.shard, "main")
        self.clock = 1700000000

    # Helpers

    def git(self, cwd, *args):
        proc = subprocess.run(["git", "-C", cwd] + list(args), env=self.env, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, "git %s: %s%s" % (" ".join(args), proc.stdout, proc.stderr))
        return proc.stdout

    def write(self, top, name, text):
        with open(os.path.join(top, name), "w") as f:
            f.write(text)

    def read(self, name):
        with open(os.path.join(self.shard, name)) as f:
            return f.read()

    def commit(self, unit, files, subject=None, body="Body."):
        """Commits files ({name: text}) in the shard under the unit's trailer, and returns the commit's name."""
        self.clock += 60
        for name, text in files.items():
            self.write(self.shard, name, text)
            self.git(self.shard, "add", "--", name)
        message = "%s\n\n%s\n\nItem: %s\n" % (subject or "[M1][x] Change %d" % self.clock, body, unit)
        date = "%d +0000" % self.clock
        proc = subprocess.run(["git", "-C", self.shard, "commit", "-q", "-F", "-", "--"] + list(files), input=message,
                              env=dict(self.env, GIT_AUTHOR_DATE=date, GIT_COMMITTER_DATE=date), capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        return self.head()

    def head(self):
        return self.git(self.shard, "rev-parse", "HEAD").strip()

    def revert(self, unit, env=None):
        return subprocess.run([ITEM, "revert", unit], cwd=self.shard, env=env or self.env, capture_output=True, text=True, timeout=120)

    def reverted(self, unit, count):
        """Runs the revert, which must succeed and make exactly count commits; returns what it printed."""
        before = self.head()
        proc = self.revert(unit)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        lines = proc.stdout.splitlines()
        self.assertEqual(lines[-1], "item: reverted %d commits of %s" % (count, unit))
        self.assertEqual(len(self.since(before)), count)
        self.assertNothingInProgress()
        return lines[:-1]

    def since(self, sha):
        """(name, subject, body, Item trailer) of the commits made after sha, newest first."""
        out = self.git(self.shard, "log", "--format=%H%x00%s%x00%b%x00%(trailers:key=Item,valueonly,separator=%x2C)%x00", sha + "..HEAD")
        fields = out.split("\0")[:-1]
        return [(fields[i].strip(), fields[i + 1], fields[i + 2], fields[i + 3]) for i in range(0, len(fields), 4)]

    def state(self):
        """Everything a failed revert must leave as it was: the commit, the index, and the files."""
        return (self.head(), self.git(self.shard, "status", "--porcelain", "--untracked-files=all"),
                self.git(self.shard, "diff"), self.git(self.shard, "diff", "--cached"))

    def assertNothingInProgress(self):
        git_dir = self.git(self.shard, "rev-parse", "--absolute-git-dir").strip()
        self.assertEqual([name for name in IN_PROGRESS if os.path.lexists(os.path.join(git_dir, name))], [])
        self.assertEqual(self.git(self.shard, "ls-files", "--unmerged"), "")
        self.assertEqual(self.git(self.shard, "symbolic-ref", "HEAD").strip(), "refs/heads/shard-0")

    def assertCouldNotRevert(self, proc, sha, state):
        self.assertEqual(proc.returncode, 1, proc.stdout + proc.stderr)
        self.assertEqual(proc.stderr.splitlines()[-1], "item: could not revert %s cleanly; the shard needs attention" % sha)
        self.assertNotIn("item: reverted", proc.stdout)
        self.assertEqual(self.state(), state)
        self.assertNothingInProgress()

    def assertSameAsMain(self):
        self.assertEqual(self.git(self.shard, "diff", "--stat", "main", "HEAD"), "")

    # The revert itself

    def test_revert_undoes_every_commit_newest_first_under_the_unit_s_trailer(self):
        first = self.commit("U/a", {"a.txt": "one\n"}, "[M1][x] First")
        second = self.commit("U/a", {"a.txt": "two\n", "b.txt": "two\n"}, "[M1][x] Second")
        other = self.commit("U/b", {"other.txt": "kept\n"})
        self.assertEqual(self.reverted("U/a", 2), [])
        made = self.since(other)
        self.assertEqual([(subject, body.strip(), unit) for _, subject, body, unit in made], [
            ("Revert: [M1][x] First", "This reverts commit %s of the unit U/a, which did not pass its judges.\n\nItem: U/a" % first, "U/a"),
            ("Revert: [M1][x] Second", "This reverts commit %s of the unit U/a, which did not pass its judges.\n\nItem: U/a" % second, "U/a"),
        ])
        self.assertEqual(self.git(self.shard, "diff", "--name-only", "main", "HEAD").split(), ["other.txt"])
        self.assertEqual(self.git(self.shard, "status", "--porcelain"), "")

    # A commit whose revert changes nothing

    def test_a_commit_whose_revert_changes_nothing_is_skipped_and_reported(self):
        gone = self.commit("U/a", {"a.txt": "one\n"}, "[M1][x] A hunk that is gone again")
        self.commit("U/a", {"b.txt": "one\n"}, "[M1][x] A hunk that is still there")
        self.commit("U/b", {"a.txt": "base\n"})
        before = self.head()
        self.assertEqual(self.reverted("U/a", 1), ["item: skipped %s: reverting it changes nothing" % gone])
        self.assertEqual([subject for _, subject, _, _ in self.since(before)], ["Revert: [M1][x] A hunk that is still there"])
        self.assertSameAsMain()
        self.assertEqual(self.git(self.shard, "status", "--porcelain"), "")

    def test_a_unit_whose_every_revert_changes_nothing_ends_with_status_0_and_no_commit(self):
        gone = self.commit("U/a", {"a.txt": "one\n"})
        self.commit("U/b", {"a.txt": "base\n"})
        self.assertEqual(self.reverted("U/a", 0), ["item: skipped %s: reverting it changes nothing" % gone])
        # The skipped commit is named by no "Revert:" commit, so every later run reports it again.
        self.assertEqual(self.reverted("U/a", 0), ["item: skipped %s: reverting it changes nothing" % gone])

    def test_a_revert_that_changes_something_is_not_taken_for_an_empty_one(self):
        # Half of the commit is gone again; the other half must still be undone.
        self.commit("U/a", {"a.txt": "one\n", "b.txt": "one\n"})
        self.commit("U/b", {"a.txt": "base\n"})
        self.assertEqual(self.reverted("U/a", 1), [])
        self.assertSameAsMain()

    # Running it again

    def test_a_second_run_reverts_no_revert_commit_and_no_commit_twice(self):
        self.commit("U/a", {"a.txt": "one\n"})
        self.commit("U/a", {"b.txt": "one\n"})
        self.reverted("U/a", 2)
        after = self.head()
        for _ in range(2):
            self.assertEqual(self.reverted("U/a", 0), [])
            self.assertEqual(self.head(), after)
        self.assertSameAsMain()
        # The revert commits stay part of the unit for the reviewers and the merge queue.
        listed = subprocess.run([ITEM, "commits", "U/a"], cwd=self.shard, env=self.env, capture_output=True, text=True)
        self.assertEqual(listed.returncode, 0, listed.stderr)
        self.assertEqual(len(listed.stdout.split()), 4)

    def test_a_run_after_one_that_stopped_half_way_continues_from_there(self):
        blocked = self.commit("U/a", {"a.txt": "one\n"}, "[M1][x] Blocked")
        self.commit("U/a", {"b.txt": "one\n"}, "[M1][x] Free")
        self.commit("U/b", {"a.txt": "two\n"})
        start = self.head()
        proc = self.revert("U/a")
        self.assertEqual(proc.returncode, 1)
        self.assertEqual([subject for _, subject, _, _ in self.since(start)], ["Revert: [M1][x] Free"])
        for _ in range(2):
            self.assertCouldNotRevert(self.revert("U/a"), blocked, self.state())
            self.assertEqual(len(self.since(start)), 1, "the revert it made is neither reverted nor made again")
        self.reverted("U/b", 1)
        before = self.head()
        self.assertEqual(self.reverted("U/a", 1), [])
        self.assertEqual([subject for _, subject, _, _ in self.since(before)], ["Revert: [M1][x] Blocked"])
        self.assertSameAsMain()

    def test_a_second_run_does_not_undo_the_same_lines_of_another_unit(self):
        self.commit("U/a", {"a.txt": "one\n"})
        self.reverted("U/a", 1)
        kept = self.commit("U/b", {"a.txt": "one\n"})
        self.assertEqual(self.reverted("U/a", 0), [])
        self.assertEqual(self.head(), kept)
        self.assertEqual(self.read("a.txt"), "one\n")

    def test_a_unit_put_back_after_its_revert_is_undone_by_reverting_what_put_it_back(self):
        self.commit("U/a", {"a.txt": "one\n"}, "[M1][x] First")
        self.reverted("U/a", 1)
        back = self.commit("U/a", {"a.txt": "one\n", "b.txt": "more\n"}, "[M1][x] Put the unit back")
        self.assertEqual(self.reverted("U/a", 1), [])
        self.assertEqual([(subject, body.split()[3]) for _, subject, body, _ in self.since(back)], [("Revert: [M1][x] Put the unit back", back)])
        self.assertSameAsMain()
        self.assertEqual(self.reverted("U/a", 0), [])

    def test_a_revert_commit_of_another_unit_is_no_reason_to_leave_a_commit_alone(self):
        # The same subject and a sentence that names this unit's commit, under another unit's trailer.
        mine = self.commit("U/a", {"a.txt": "one\n"})
        self.commit("U/b", {"other.txt": "x\n"}, "Revert: [M1][x] Change", "This reverts commit %s of the unit U/a, which did not pass its judges." % mine)
        self.assertEqual(self.reverted("U/a", 1), [])
        self.assertEqual(self.read("a.txt"), "base\n")

    def test_a_revert_commit_that_names_no_commit_stops_the_revert(self):
        self.commit("U/a", {"a.txt": "one\n"})
        unreadable = self.commit("U/a", {"b.txt": "one\n"}, "Revert: [M1][x] Something", "It reverts commit %s by hand." % ("0" * 40))
        state = self.state()
        proc = self.revert("U/a")
        self.assertEqual(proc.returncode, 1, proc.stdout + proc.stderr)
        self.assertEqual(proc.stderr.strip(), 'item: could not revert U/a: its commit %s is a "Revert:" commit that names no commit; '
                         "the shard needs attention" % unreadable)
        self.assertEqual(proc.stdout, "")
        self.assertEqual(self.state(), state)
        self.assertNothingInProgress()

    # "Revert:" commits of "Revert:" commits, which this tool made in cycle 9

    SENTENCE = "This reverts commit %s of the unit U/a, which did not pass its judges."

    def test_a_commit_whose_revert_was_itself_reverted_is_reverted_anew(self):
        first = self.commit("U/a", {"a.txt": "one\n"}, "[M1][x] First")
        second = self.commit("U/a", {"b.txt": "one\n"}, "[M1][x] Second")
        undo = self.commit("U/a", {"b.txt": "base\n"}, "Revert: [M1][x] Second", self.SENTENCE % second)
        back = self.commit("U/a", {"b.txt": "one\n"}, "Revert: Revert: [M1][x] Second", self.SENTENCE % undo)
        self.assertEqual(self.reverted("U/a", 2), [])
        self.assertEqual([(subject, body.split()[3]) for _, subject, body, _ in self.since(back)],
                         [("Revert: [M1][x] First", first), ("Revert: [M1][x] Second", second)])
        self.assertEqual((self.read("a.txt"), self.read("b.txt")), ("base\n", "base\n"))
        self.assertSameAsMain()
        after = self.head()
        self.assertEqual(self.reverted("U/a", 0), [])
        self.assertEqual(self.head(), after)

    def test_a_revert_put_back_and_made_a_third_time_is_in_force(self):
        first = self.commit("U/a", {"a.txt": "one\n"}, "[M1][x] First")
        undo = self.commit("U/a", {"a.txt": "base\n"}, "Revert: [M1][x] First", self.SENTENCE % first)
        back = self.commit("U/a", {"a.txt": "one\n"}, "Revert: Revert: [M1][x] First", self.SENTENCE % undo)
        again = self.commit("U/a", {"a.txt": "base\n"}, "Revert: Revert: Revert: [M1][x] First", self.SENTENCE % back)
        self.assertEqual(self.reverted("U/a", 0), [])
        self.assertEqual(self.head(), again)
        self.assertSameAsMain()

    def test_a_revert_of_a_revert_that_is_not_in_the_shard_stops_the_revert(self):
        first = self.commit("U/a", {"a.txt": "one\n"}, "[M1][x] First")
        self.commit("U/a", {"a.txt": "base\n"}, "Revert: [M1][x] First", self.SENTENCE % first)
        gone = "1" * 40
        back = self.commit("U/a", {"a.txt": "one\n"}, "Revert: Revert: [M1][x] First", self.SENTENCE % gone)
        state = self.state()
        proc = self.revert("U/a")
        self.assertEqual(proc.returncode, 1, proc.stdout + proc.stderr)
        self.assertEqual(proc.stderr.strip(), 'item: could not revert U/a: its commit %s reverts a "Revert:" commit, %s, that is not one '
                         "of the unit in the shard; the shard needs attention" % (back, gone))
        self.assertEqual(proc.stdout, "")
        self.assertEqual(self.state(), state)
        self.assertNothingInProgress()

    # A revert that cannot be made

    def test_a_conflict_leaves_nothing_in_progress_and_no_other_worker_s_file_changed(self):
        blocked = self.commit("U/a", {"a.txt": "one\n"})
        self.commit("U/b", {"a.txt": "two\n"})
        # What other workers of the shard have under way: a staged file, an unstaged change, an untracked file.
        self.write(self.shard, "staged.txt", "staged\n")
        self.git(self.shard, "add", "--", "staged.txt")
        self.write(self.shard, "other.txt", "unstaged\n")
        self.write(self.shard, "untracked.txt", "untracked\n")
        state = self.state()
        self.assertIn("A  staged.txt", state[1])
        for _ in range(2):
            proc = self.revert("U/a")
            self.assertCouldNotRevert(proc, blocked, state)
            self.assertIn("CONFLICT", proc.stderr)
            self.assertIn("a.txt", proc.stderr)
        self.assertEqual((self.read("a.txt"), self.read("other.txt"), self.read("untracked.txt")), ("two\n", "unstaged\n", "untracked\n"))

    def test_uncommitted_changes_to_a_file_of_the_revert_stop_it_with_nothing_in_progress(self):
        for how in ("unstaged", "staged"):
            with self.subTest(how=how):
                blocked = self.commit("U/a", {"a.txt": "one %s\n" % how})
                self.write(self.shard, "a.txt", "uncommitted\n")
                if how == "staged":
                    self.git(self.shard, "add", "--", "a.txt")
                state = self.state()
                self.assertCouldNotRevert(self.revert("U/a"), blocked, state)
                self.assertEqual(self.read("a.txt"), "uncommitted\n")
                self.git(self.shard, "checkout", "HEAD", "--", "a.txt")
                self.assertEqual(self.reverted("U/a", 1), [])
                self.assertSameAsMain()

    def test_an_untracked_file_in_the_way_stops_the_revert_with_nothing_in_progress(self):
        self.git(self.shard, "rm", "-q", "--", "b.txt")
        self.git(self.shard, "commit", "-q", "-m", "[M1][x] Remove a file\n\nBody.\n\nItem: U/a", "--", "b.txt")
        blocked = self.head()
        # Reverting the commit would write b.txt, which is now an untracked file of somebody.
        self.write(self.shard, "b.txt", "mine\n")
        state = self.state()
        self.assertIn("?? b.txt", state[1])
        self.assertCouldNotRevert(self.revert("U/a"), blocked, state)
        self.assertEqual(self.read("b.txt"), "mine\n")
        os.remove(os.path.join(self.shard, "b.txt"))
        self.assertEqual(self.reverted("U/a", 1), [])
        self.assertSameAsMain()

    def test_a_successful_revert_keeps_and_does_not_commit_what_other_workers_have_under_way(self):
        self.commit("U/a", {"a.txt": "one\n"})
        self.write(self.shard, "staged.txt", "staged\n")
        self.git(self.shard, "add", "--", "staged.txt")
        self.write(self.shard, "other.txt", "unstaged\n")
        before = self.head()
        self.assertEqual(self.reverted("U/a", 1), [])
        self.assertEqual(self.git(self.shard, "show", "--format=", "--name-only", "HEAD").split(), ["a.txt"])
        self.assertEqual(self.git(self.shard, "status", "--porcelain").splitlines(), [" M other.txt", "A  staged.txt"])
        self.assertEqual(len(self.since(before)), 1)

    def test_a_failure_of_git_is_not_reported_as_a_commit_that_cannot_be_reverted(self):
        self.commit("U/a", {"a.txt": "one\n"})
        real = subprocess.run(["sh", "-c", "command -v git"], env=self.env, capture_output=True, text=True).stdout.strip()
        self.assertTrue(real)
        bin_dir = os.path.join(self.base, "bin")
        os.makedirs(bin_dir)
        for broken, named in (("merge-tree", "item: git merge-tree failed with status 97 on "),
                              ("commit-tree", "item: git commit-tree failed on the revert of ")):
            with self.subTest(broken=broken):
                wrapper = os.path.join(bin_dir, "git")
                with open(wrapper, "w") as f:
                    f.write('#!/bin/sh\nif [ "$1" = %s ]; then echo broken >&2; exit 97; fi\nexec %s "$@"\n' % (broken, real))
                os.chmod(wrapper, os.stat(wrapper).st_mode | stat.S_IXUSR)
                state = self.state()
                proc = self.revert("U/a", env=dict(self.env, PATH=bin_dir + os.pathsep + self.env["PATH"]))
                self.assertEqual(proc.returncode, 3, proc.stdout + proc.stderr)
                self.assertTrue(proc.stderr.splitlines()[-1].startswith(named), proc.stderr)
                self.assertNotIn("could not revert", proc.stderr)
                self.assertNotIn("item: reverted", proc.stdout)
                self.assertEqual(self.state(), state)
                self.assertNothingInProgress()
        self.assertEqual(self.reverted("U/a", 1), [])


if __name__ == "__main__":
    unittest.main()
