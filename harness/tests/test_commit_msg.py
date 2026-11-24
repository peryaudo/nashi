#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/git-hooks/commit-msg, run by `make check` through test_merge_request.py.

Each test builds a throwaway repository with a root worktree on main and a shard worktree on
shard-0 whose core.hooksPath is the real hook directory, and commits with `git commit -F -` as the
workers do. What the hook must guarantee is stated against the real harness/item: a message it
accepts in a shard names exactly one unit, and harness/item lists the commit under that unit.
"""
import os
import subprocess
import tempfile
import unittest

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HOOKS = os.path.join(HARNESS, "git-hooks")
ITEM = os.path.join(HARNESS, "item")

HEAD = "[M1][x] Change one thing\n\nWhat changed and why.\n\n"
CO = "Co-Authored-By: Someone <s@example.invalid>"

# Messages a shard accepts, each naming the unit U/a.
ACCEPTED = {
    "the template": HEAD + "Item: U/a\n",
    "Item then Co-Authored-By in one block": HEAD + "Item: U/a\n" + CO + "\n",
    "Co-Authored-By then Item in one block": HEAD + CO + "\nItem: U/a\n",
    "blank lines after the block": HEAD + "Item: U/a\n" + CO + "\n\n\n",
    "two paragraphs of description": HEAD + "A second paragraph.\n\nItem: U/a\n",
    "a description that mentions the word": "[M1][x] Change\n\nThe Item: line moved, and the item: too.\n\nItem: U/a\n",
    "a comment line inside the block": HEAD + "Item: U/a\n# a comment\n" + CO + "\n",
}

# Messages a shard rejects, with a phrase of the diagnostic.
OUTSIDE = "outside the last paragraph"
REJECTED = {
    "the cycle 6 case: Item, blank line, Co-Authored-By": (HEAD + "Item: U/a\n\n" + CO + "\n", OUTSIDE),
    "Item, blank line, Claude-Session": (HEAD + "Item: U/a\n\nClaude-Session: abc\n", OUTSIDE),
    "Item before the description": ("[M1][x] Change\n\nItem: U/a\n\nWhat changed and why.\n\n" + CO + "\n", OUTSIDE),
    "one Item in the body and one in the block": ("[M1][x] Change\n\nItem: U/a\n\nWhat changed.\n\nItem: U/a\n", OUTSIDE),
    "Item in a paragraph that also holds prose": ("[M1][x] Change\n\nWhat changed.\n\nSome prose here\nItem: U/a\n", OUTSIDE),
    "lower-case key outside the block": (HEAD + "item: U/a\n\n" + CO + "\n", OUTSIDE),
    "two Item trailers in the block": (HEAD + "Item: U/a\nItem: U/b\n", "exactly one"),
    "the same Item trailer twice": (HEAD + "Item: U/a\nItem: U/a\n", "exactly one"),
    "no Item at all": (HEAD + CO + "\n", "exactly one"),
    "no trailer at all": ("[M1][x] Change\n\nWhat changed and why.\n", "exactly one"),
    "a value folded onto a second line": (HEAD + "Item: U/a\n  and more\n", "on one line"),
    "a value with a space": (HEAD + "Item: U/a b\n", "on one line"),
    "a value with a comma": (HEAD + "Item: U/a,U/b\n", "on one line"),
    "an empty value": (HEAD + "Item: \n" + CO + "\n", "on one line"),
    "lower-case key in the block": (HEAD + "item: U/a\n", "on one line"),
    "no space after the colon": (HEAD + "Item:U/a\n", "on one line"),
    "a space before the colon": (HEAD + "Item : U/a\n", "on one line"),
    "an indented Item line": (HEAD + CO + "\n Item: U/a\n", "Item"),
    "the tag in the subject": ("[M1][x] Change (item: U/a)\n\nWhat changed and why.\n\nItem: U/a\n", "not in the subject"),
    "the block followed by prose": (HEAD + "Item: U/a\n\nAnd a closing remark.\n", OUTSIDE),
    # git ends a line at LF only, so a lone CR leaves one trailer whose value is no unit id.
    "a lone CR between Item and Co-Authored-By": (HEAD + "Item: U/a\r" + CO + "\n", "on one line"),
    "a lone CR after the id": (HEAD + "Item: U/a\rmore\n", "on one line"),
    "a lone CR before Item": (HEAD + CO + "\rItem: U/a\n", "exactly one"),
    "a lone CR between the description and Item": ("[M1][x] Change one thing\n\nWhat changed and why.\rItem: U/a\n", "exactly one"),
    "CR CR in place of the blank line before Co-Authored-By": (HEAD + "Item: U/a\r\r" + CO + "\n", "on one line"),
    "a form feed line after the block": (HEAD + "Item: U/a\n\x0c\n", "trailers go last"),
    "a separator character in the id": (HEAD + "Item: U/a\x1fU/b\n", "on one line"),
}


class CommitMsgTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        base = os.path.realpath(self.tmp.name)
        self.root = os.path.join(base, "repo")
        self.shard = os.path.join(self.root, ".worktrees", "shard-0")
        self.env = {
            "PATH": os.environ["PATH"], "HOME": base, "LC_ALL": "C.UTF-8",
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid",
        }
        os.makedirs(self.root)
        self.git(self.root, "init", "-q", "-b", "main")
        with open(os.path.join(self.root, ".gitignore"), "w") as f:
            f.write(".worktrees/\n")
        self.git(self.root, "add", "--", ".gitignore")
        self.git(self.root, "commit", "-q", "-m", "base")
        self.git(self.root, "config", "core.hooksPath", HOOKS)
        self.git(self.root, "worktree", "add", "-q", "-b", "shard-0", self.shard, "main")
        self.count = 0

    def git(self, cwd, *args):
        proc = subprocess.run(["git", "-C", cwd] + list(args), env=self.env, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, "git %s: %s%s" % (" ".join(args), proc.stdout, proc.stderr))
        return proc.stdout

    def try_commit(self, top, message, extra=()):
        """Commits a new file in the worktree with the message on standard input, as workers do."""
        self.count += 1
        name = "file%d.txt" % self.count
        with open(os.path.join(top, name), "w") as f:
            f.write("x\n")
        self.git(top, "add", "--", name)
        proc = subprocess.run(["git", "-C", top, "commit", "-q"] + list(extra) + ["-F", "-", "--", name],
                              input=message.encode(), env=self.env, capture_output=True)
        proc.stderr = proc.stderr.decode("utf-8", "replace")
        if proc.returncode != 0:
            self.git(top, "rm", "-q", "--cached", "--", name)
            os.remove(os.path.join(top, name))
        return proc

    def head(self, top):
        return self.git(top, "rev-parse", "HEAD").strip()

    def listed(self, unit):
        proc = subprocess.run([ITEM, "commits", unit], cwd=self.shard, env=self.env, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return [line for line in proc.stdout.splitlines() if line]

    def test_accepted_messages_are_listed_by_harness_item(self):
        for what, message in ACCEPTED.items():
            with self.subTest(what=what):
                proc = self.try_commit(self.shard, message)
                self.assertEqual(proc.returncode, 0, proc.stderr)
                self.assertEqual(self.listed("U/a")[-1], self.head(self.shard))
        self.assertEqual(len(self.listed("U/a")), len(ACCEPTED))
        self.assertEqual(self.listed("U/b"), [])

    def test_rejected_messages_leave_no_commit(self):
        before = self.head(self.shard)
        for what, (message, phrase) in REJECTED.items():
            with self.subTest(what=what):
                proc = self.try_commit(self.shard, message)
                self.assertNotEqual(proc.returncode, 0, "accepted: %r" % message)
                self.assertIn("does not follow harness/commit-template.txt", proc.stderr)
                self.assertIn(phrase, proc.stderr)
                self.assertEqual(self.head(self.shard), before)

    def test_the_rejected_message_of_cycle_6_is_one_harness_item_does_not_list(self):
        # Without the hook the commit exists and no unit holds it: this is what the hook prevents.
        message = REJECTED["the cycle 6 case: Item, blank line, Co-Authored-By"][0]
        proc = self.try_commit(self.shard, message, extra=["--no-verify"])
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertEqual(self.listed("U/a"), [])

    def test_whatever_the_hook_accepts_harness_item_lists(self):
        # Every arrangement of these paragraphs: the hook may reject any of them, but one it accepts
        # must name U/a to harness/item. A paragraph of comment lines is kept by `git commit -F`.
        blocks = ["Item: U/a", CO, "Item: U/a\n" + CO, CO + "\nItem: U/a", "Plain prose.", "# a comment",
                  "Reviewed-by: R <r@example.invalid>", "Item: U/a\nPlain prose.", "Signed-off-by: S <s@example.invalid>\nprose\nItem: U/a",
                  "Item: U/a\r" + CO, CO + "\rItem: U/a", "Item: U/a\r", "\rItem: U/a", "Item: U/a\r\n" + CO, "Item: U/a\x1f"]
        accepted = 0
        for first in blocks:
            for second in [None] + blocks:
                message = HEAD + first + "\n" + ("\n" + second + "\n" if second else "")
                with self.subTest(message=message):
                    before = self.listed("U/a")
                    proc = self.try_commit(self.shard, message)
                    if proc.returncode == 0:
                        accepted += 1
                        self.assertEqual(self.listed("U/a"), before + [self.head(self.shard)])
                    else:
                        self.assertEqual(self.listed("U/a"), before)
        self.assertGreaterEqual(accepted, 4)

    def test_lone_cr_message_is_one_harness_item_does_not_list(self):
        # Without the hook git stores one trailer whose value runs past the CR, and no unit holds the commit.
        message = REJECTED["a lone CR between Item and Co-Authored-By"][0]
        proc = self.try_commit(self.shard, message, extra=["--no-verify"])
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertEqual(self.listed("U/a"), [])

    def test_separator_character_in_the_subject_is_accepted_and_listed(self):
        proc = self.try_commit(self.shard, "[M1][x] Sep \x1f here\n\nWhat changed and why.\n\nItem: U/a\n")
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertEqual(self.listed("U/a"), [self.head(self.shard)])

    def test_root_worktree_needs_no_item_but_rejects_one_git_does_not_read(self):
        self.assertEqual(self.try_commit(self.root, HEAD.rstrip("\n") + "\n").returncode, 0)
        self.assertEqual(self.try_commit(self.root, HEAD + "Item: U/a\n" + CO + "\n").returncode, 0)
        before = self.head(self.root)
        proc = self.try_commit(self.root, HEAD + "Item: U/a\n\n" + CO + "\n")
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn(OUTSIDE, proc.stderr)
        self.assertEqual(self.head(self.root), before)

    def test_reverts_made_by_git_are_not_checked(self):
        self.assertEqual(self.try_commit(self.shard, ACCEPTED["the template"]).returncode, 0)
        self.git(self.shard, "revert", "--no-edit", "HEAD")
        self.assertTrue(self.git(self.shard, "log", "-1", "--format=%s").startswith("Revert "))


if __name__ == "__main__":
    unittest.main()
