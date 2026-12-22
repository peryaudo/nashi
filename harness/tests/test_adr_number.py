#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/adr-number, which reserves the next free ADR number, run by `make check`
(tools/check). Each test makes a repository of its own, with main and item worktrees."""
import fcntl
import os
import stat
import subprocess
import tempfile
import time
import unittest
import sys

sys.path.append(os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
from hang_limit import HANG_LIMIT

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TOOL = os.path.join(REPO, "harness", "adr-number")


def decisions(*numbers):
    return "# DECISIONS\n" + "".join("\n## ADR-%04d — Title %d\n\n- Text.\n" % (n, n) for n in numbers)


class AdrNumberTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        base = os.path.realpath(self.tmp.name)
        self.root = os.path.join(base, "re po")
        self.env = {
            "PATH": os.environ["PATH"], "HOME": base, "LC_ALL": "C.UTF-8",
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid",
        }
        os.makedirs(self.root)
        self.git(self.root, "init", "-q", "-b", "main")
        self.write(self.root, ".gitignore", ".worktrees/\n")
        self.write(self.root, "DECISIONS.md", decisions(1, 2, 7))
        self.git(self.root, "add", "--", ".gitignore", "DECISIONS.md")
        self.git(self.root, "commit", "-q", "-m", "base")
        self.common = os.path.join(self.root, ".git")

    def git(self, cwd, *args):
        proc = subprocess.run(["git", "-C", cwd] + list(args), env=self.env, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, "git %s: %s" % (" ".join(args), proc.stderr))
        return proc.stdout

    def write(self, top, name, content):
        with open(os.path.join(top, name), "w", encoding="utf-8") as f:
            f.write(content)

    def worktree(self, name):
        path = os.path.join(self.root, ".worktrees", name)
        self.git(self.root, "worktree", "add", "-q", "-b", "item/" + name, path, "main")
        return path

    def start(self, cwd):
        return subprocess.Popen([TOOL], cwd=cwd, env=self.env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)

    def run_tool(self, cwd, *argv):
        proc = subprocess.run([TOOL] + list(argv), cwd=cwd, env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)
        return proc.returncode, proc.stdout, proc.stderr

    def reservations(self):
        path = os.path.join(self.common, "adr-numbers")
        if not os.path.lexists(path) or not stat.S_ISREG(os.lstat(path).st_mode):
            return None
        with open(path, "rb") as f:
            return [line.split(b"\t")[0].decode("utf-8", "replace") for line in f.read().splitlines()]

    def assertReserved(self, cwd, expected):
        self.assertEqual(self.run_tool(cwd), (0, expected + "\n", ""))

    def assertRefused(self, cwd, said):
        before = self.reservations()
        status, out, err = self.run_tool(cwd)
        self.assertEqual((status, out), (1, ""), err)
        self.assertIn(said, err)
        self.assertEqual(self.reservations(), before)

    # The number

    def test_the_first_number_follows_the_highest_of_main(self):
        self.assertReserved(self.root, "ADR-0008")
        self.assertEqual(self.reservations(), ["0008"])

    def test_without_a_record_none_is_held_before_the_first_call(self):
        self.assertIsNone(self.reservations())

    def test_each_call_gives_the_next_number_and_records_it(self):
        item = self.worktree("a")
        self.assertReserved(self.root, "ADR-0008")
        self.assertReserved(item, "ADR-0009")
        self.assertReserved(os.path.join(self.root, ".worktrees"), "ADR-0010")
        with open(os.path.join(self.common, "adr-numbers"), encoding="utf-8") as f:
            lines = f.read().splitlines()
        self.assertEqual(lines, ["0008\t%s\tmain" % self.root, "0009\t%s\titem/a" % item, "0010\t%s\tmain" % self.root])

    def test_a_number_main_gained_since_is_never_given_again(self):
        self.assertReserved(self.root, "ADR-0008")
        self.write(self.root, "DECISIONS.md", decisions(1, 2, 7, 8, 30))
        self.git(self.root, "commit", "-q", "-m", "more", "--", "DECISIONS.md")
        self.assertReserved(self.root, "ADR-0031")

    def test_an_adr_written_in_a_worktree_without_a_reservation_counts(self):
        item = self.worktree("a")
        self.write(item, "DECISIONS.md", decisions(1, 2, 7, 12))
        self.assertReserved(self.root, "ADR-0013")
        self.write(self.root, "DECISIONS.md", decisions(1, 2, 7, 40))
        self.assertReserved(item, "ADR-0041")

    def test_a_reservation_above_every_file_counts(self):
        self.write(self.common, "adr-numbers", "0050\t/x\titem/x\n")
        self.assertReserved(self.root, "ADR-0051")

    def test_numbers_past_four_digits_are_printed_whole(self):
        self.write(self.root, "DECISIONS.md", decisions(1, 9999))
        self.git(self.root, "commit", "-q", "-m", "more", "--", "DECISIONS.md")
        self.assertReserved(self.root, "ADR-10000")

    def test_a_prunable_worktree_is_passed_over(self):
        item = self.worktree("a")
        os.rename(item, item + "-gone")
        self.assertReserved(self.root, "ADR-0008")

    # Two callers at once

    def test_two_callers_while_the_lock_is_held_wait_and_then_get_two_numbers(self):
        item = self.worktree("a")
        handle = os.open(os.path.join(self.common, "adr-numbers.lock"), os.O_RDWR | os.O_CREAT, 0o644)
        try:
            fcntl.flock(handle, fcntl.LOCK_EX)
            callers = [self.start(self.root), self.start(item)]
            time.sleep(1.5)
            self.assertEqual([c.poll() for c in callers], [None, None])
            self.assertIsNone(self.reservations())
        finally:
            os.close(handle)
        outputs = [c.communicate(timeout=HANG_LIMIT) for c in callers]
        self.assertEqual([c.returncode for c in callers], [0, 0], outputs)
        self.assertEqual(sorted(out for out, _ in outputs), ["ADR-0008\n", "ADR-0009\n"])
        self.assertEqual(sorted(self.reservations()), ["0008", "0009"])

    def test_many_callers_at_once_in_two_worktrees_get_distinct_consecutive_numbers(self):
        tops = [self.root, self.worktree("a")]
        callers = [self.start(tops[i % 2]) for i in range(16)]
        outputs = [c.communicate(timeout=HANG_LIMIT) for c in callers]
        self.assertEqual([c.returncode for c in callers], [0] * 16, outputs)
        self.assertEqual(sorted(out for out, _ in outputs), ["ADR-%04d\n" % n for n in range(8, 24)])
        self.assertEqual(sorted(self.reservations()), ["%04d" % n for n in range(8, 24)])

    # Inputs that are missing or malformed

    def test_usage(self):
        status, out, err = self.run_tool(self.root, "extra")
        self.assertEqual((status, out), (2, ""))
        self.assertTrue(err.startswith("usage: harness/adr-number"), err)

    def test_without_main_nothing_is_reserved(self):
        self.git(self.root, "branch", "-m", "main", "trunk")
        self.assertRefused(self.root, "there is no branch main")

    def test_main_without_decisions_nothing_is_reserved(self):
        self.git(self.root, "rm", "-q", "DECISIONS.md")
        self.git(self.root, "commit", "-q", "-m", "gone")
        self.write(self.root, "DECISIONS.md", decisions(1))
        self.assertRefused(self.root, "main holds no DECISIONS.md")

    def test_a_worktree_whose_decisions_is_missing_or_not_a_regular_file_reserves_nothing(self):
        item = self.worktree("a")
        path = os.path.join(item, "DECISIONS.md")
        os.unlink(path)
        self.assertRefused(self.root, "%s is missing" % path)
        os.symlink(os.path.join(self.root, "DECISIONS.md"), path)
        self.assertRefused(self.root, "%s is not a regular file" % path)
        os.unlink(path)
        os.mkdir(path)
        self.assertRefused(self.root, "%s is not a regular file" % path)
        os.rmdir(path)
        os.mkfifo(path)
        self.assertRefused(self.root, "%s is not a regular file" % path)

    def test_a_malformed_or_duplicated_reservation_reserves_nothing(self):
        record = os.path.join(self.common, "adr-numbers")
        for content, said in (("0008 /x item/x\n", "adr-numbers:1: not"), ("0008\t/x\titem/x", "adr-numbers:1: not"),
                              ("0008\t/x\ta\n0008\t/y\tb\n", "holds a number twice"), ("\xff\n", "adr-numbers:1: not")):
            with self.subTest(content=content):
                self.write(self.common, "adr-numbers", content)
                self.assertRefused(self.root, said)
        with open(record, "wb") as f:
            f.write(b"\xff\n")
        self.assertRefused(self.root, "is not UTF-8")

    def test_reservations_or_lock_that_are_not_regular_files_reserve_nothing(self):
        for name in ("adr-numbers", "adr-numbers.lock"):
            path = os.path.join(self.common, name)
            if os.path.lexists(path):
                os.unlink(path)
            for make in (lambda p: os.symlink(os.path.join(self.root, "DECISIONS.md"), p), os.mkdir, os.mkfifo):
                with self.subTest(name=name, make=make):
                    make(path)
                    try:
                        self.assertRefused(self.root, "%s is not a regular file" % path)
                    finally:
                        (os.rmdir if os.path.isdir(path) and not os.path.islink(path) else os.unlink)(path)


if __name__ == "__main__":
    unittest.main()
