#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Two branches that add tests at one place of a shared test file, joined by tools/appends-merge
through git, run by `make check` (tools/check). The files are the repository's own."""
import ast
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

REPO = str(Path(__file__).resolve().parents[2])
sys.path.append(os.path.join(REPO, "harness"))
from hang_limit import HANG_LIMIT

LIVE_SESSION = "Tests/NashiBuildTests/test_live_session.py"
DISPATCH = "harness/tests/test_dispatch.py"
SHARED = ("Tests/NashiBuildTests/test_build.py", LIVE_SESSION, DISPATCH)


def current(name):
    with open(os.path.join(REPO, name), encoding="utf-8") as stream:
        return stream.read()


def method(name, value="1"):
    return ["    def test_fixture_%s(self):\n" % name, "        fixture = %s\n" % value,
            "        self.assertTrue(fixture)\n", "\n"]


def end_of_last_class(lines):
    """Where a method is appended to the last class that holds a test: after its last line and one
    blank line."""
    classes = [node for node in ast.parse("".join(lines)).body if isinstance(node, ast.ClassDef)]
    end = classes[-1].end_lineno
    return end + 1


class JoinedBranches(unittest.TestCase):
    """A repository that holds the shared test files, .gitattributes and the driver of the working
    tree, with a branch of each of two items in a worktree of its own."""

    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        base = os.path.realpath(temporary.name)
        self.root = os.path.join(base, "repository")
        self.items = [os.path.join(base, "item_" + name) for name in ("a", "b")]
        self.env = {
            "PATH": os.environ["PATH"], "HOME": base, "LC_ALL": "C.UTF-8",
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid",
        }
        os.mkdir(self.root)
        self.git(self.root, "init", "-q", "-b", "main")
        names = SHARED + (".gitattributes", "tools/appends-merge")
        for name in names:
            os.makedirs(os.path.dirname(os.path.join(self.root, name)), exist_ok=True)
            shutil.copy(os.path.join(REPO, name), os.path.join(self.root, name))
        self.git(self.root, "add", "--", *names)
        self.git(self.root, "commit", "-q", "-m", "first", "--", *names)
        subprocess.run([os.path.join(self.root, "tools", "appends-merge"), "--register"], cwd=self.root,
                       env=self.env, check=True, capture_output=True, timeout=HANG_LIMIT)
        for name, path in zip(("a", "b"), self.items):
            self.git(self.root, "worktree", "add", "-q", "-b", "item/" + name, path, "main")

    def git(self, cwd, *args, ok=True):
        done = subprocess.run(["git", "-C", cwd, *args], env=self.env, capture_output=True, text=True,
                              timeout=HANG_LIMIT)
        if ok:
            self.assertEqual(done.returncode, 0, "git %s: %s%s" % (" ".join(args), done.stdout, done.stderr))
        return done

    def write(self, top, name, text):
        with open(os.path.join(top, name), "w", encoding="utf-8") as stream:
            stream.write(text)

    def read(self, top, name):
        with open(os.path.join(top, name), encoding="utf-8") as stream:
            return stream.read()

    def branches(self, name, first, second):
        """Commits one text of the file on each item branch and merges the second into the first."""
        for item, text in zip(self.items, (first, second)):
            self.write(item, name, text)
            self.git(item, "commit", "-q", "-m", "tests", "--", name)
        return self.git(self.items[0], "merge", "-q", "--no-edit", "item/b", ok=False)

    def check_joined(self, name):
        lines = current(name).splitlines(True)
        at = end_of_last_class(lines)
        before = lines[:at]
        if before[-1] != "\n":
            before = before + ["\n"]
        after = lines[at:]
        first = "".join(before + method("a") + after)
        second = "".join(before + method("b") + after)
        merged = self.branches(name, first, second)
        self.assertEqual(merged.returncode, 0, merged.stdout + merged.stderr)
        self.assertEqual(self.read(self.items[0], name), "".join(before + method("a") + method("b") + after))

    def check_two_changes(self, name, one, two):
        """Two changes of one test that is there."""
        merged = self.branches(name, one, two)
        self.assertEqual(merged.returncode, 1, merged.stdout + merged.stderr)
        self.assertEqual(self.git(self.items[0], "diff", "--name-only", "--diff-filter=U").stdout, name + "\n")
        unmerged = self.read(self.items[0], name)
        for marker in ("<<<<<<< ours\n", "\n=======\n", ">>>>>>> theirs\n"):
            self.assertIn(marker, unmerged)

    def changed_twice(self, name):
        """The file with one test, and two items' changes of it whose lines do not meet."""
        lines = current(name).splitlines(True)
        at = end_of_last_class(lines)
        test = method("changed")
        test[2:2] = ["        first = 1\n", "        second = 2\n"]
        base = "".join(lines[:at] + ["\n"] + test + lines[at:])
        self.write(self.root, name, base)
        self.git(self.root, "commit", "-q", "-m", "a test", "--", name)
        for item in self.items:
            self.git(item, "reset", "-q", "--keep", "main")
        return (base.replace("        fixture = 1\n        first = 1\n", "        fixture = 1\n        one()\n        first = 1\n"),
                base.replace("        second = 2\n", "        second = 2\n        two()\n"))

    def neighbours(self, name):
        """The file with two tests in a class of its own, one after the other, committed on every
        branch; returns its text."""
        lines = current(name).splitlines(True)
        at = end_of_last_class(lines)
        base = "".join(lines[:at] + ["\n"] + method("first") + method("second") + lines[at:])
        self.write(self.root, name, base)
        self.git(self.root, "commit", "-q", "-m", "two tests", "--", name)
        for item in self.items:
            self.git(item, "reset", "-q", "--keep", "main")
        return base

    def check_both(self, name, one, two, both):
        merged = self.branches(name, one, two)
        self.assertEqual(merged.returncode, 0, merged.stdout + merged.stderr)
        self.assertEqual(self.read(self.items[0], name), both)

    def test_changes_of_two_neighbouring_tests_are_joined(self):
        base = self.neighbours(LIVE_SESSION)
        first, second = "".join(method("first")), "".join(method("second"))
        one = base.replace(first, "".join(method("first", "2")))
        two = base.replace(second, "".join(method("second", "3")))
        self.check_both(LIVE_SESSION, one, two, one.replace(second, "".join(method("second", "3"))))

    def extended_and_added(self, name, extension_first):
        """One item adds a line at the end of the last test of a class, the other a test after it."""
        base = self.neighbours(name)
        second, added = "".join(method("second")), "".join(method("added"))
        longer = second.replace("assertTrue(fixture)\n", "assertTrue(fixture)\n        self.more()\n")
        extension, addition = base.replace(second, longer), base.replace(second, second + added)
        sides = (extension, addition) if extension_first else (addition, extension)
        self.check_both(name, *sides, base.replace(second, longer + added))

    def test_a_test_extended_on_ours_and_one_added_after_it_are_joined(self):
        self.extended_and_added(LIVE_SESSION, True)

    def test_a_test_extended_on_theirs_and_one_added_after_it_are_joined(self):
        self.extended_and_added(LIVE_SESSION, False)

    def test_a_test_changed_inside_and_one_added_after_it_are_joined(self):
        base = self.neighbours(DISPATCH)
        second, added = "".join(method("second")), "".join(method("added"))
        changed = "".join(method("second", "2"))
        self.check_both(DISPATCH, base.replace(second, second + added), base.replace(second, changed),
                        base.replace(second, changed + added))

    def constant_edited_beside_new_tests(self, name):
        """Each item edits a line of its own of one module constant and adds a test."""
        lines = current(name).splitlines(True)
        constant = ['FIXTURE_APP = """\\\n', "one\n", "two\n", "three\n", "four\n", "five\n", '"""\n', "\n", "\n"]
        first_class = next(node for node in ast.parse("".join(lines)).body if isinstance(node, ast.ClassDef))
        start = min(node.lineno for node in [first_class, *first_class.decorator_list]) - 1
        lines[start:start] = constant
        base = "".join(lines)
        self.write(self.root, name, base)
        self.git(self.root, "commit", "-q", "-m", "a constant", "--", name)
        for item in self.items:
            self.git(item, "reset", "-q", "--keep", "main")
        at = end_of_last_class(lines)
        def side(text, new):
            changed = text.splitlines(True)
            return "".join(changed[:at] + ["\n"] + new + changed[at:])
        one = base.replace("one\ntwo\n", "one\ntwo of a\n")
        two = base.replace("four\nfive\n", "four of b\nfive\n")
        both = one.replace("four\nfive\n", "four of b\nfive\n")
        self.check_both(name, side(one, method("a")), side(two, method("b")),
                        side(both, method("a") + ["\n"] + method("b")))

    def test_two_edits_of_one_live_session_constant_beside_new_tests_are_joined(self):
        self.constant_edited_beside_new_tests(LIVE_SESSION)

    def test_two_edits_of_one_dispatch_constant_beside_new_tests_are_joined(self):
        self.constant_edited_beside_new_tests(DISPATCH)

    def test_two_tests_added_to_the_live_session_tests_are_joined(self):
        self.check_joined(LIVE_SESSION)

    def test_two_tests_added_to_the_dispatch_tests_are_joined(self):
        self.check_joined(DISPATCH)

    def test_two_changes_of_one_live_session_test_stay_a_conflict(self):
        self.check_two_changes(LIVE_SESSION, *self.changed_twice(LIVE_SESSION))

    def test_two_changes_of_one_dispatch_test_stay_a_conflict(self):
        self.check_two_changes(DISPATCH, *self.changed_twice(DISPATCH))

    def test_two_lines_added_at_one_place_of_a_test_stay_a_conflict(self):
        one, _ = self.changed_twice(LIVE_SESSION)
        self.check_two_changes(LIVE_SESSION, one, one.replace("        one()\n", "        two()\n"))

    def test_the_swift_test_file_keeps_git_merge_since_no_driver_reads_where_a_test_ends(self):
        done = subprocess.run(["git", "-C", REPO, "check-attr", "merge", "--", "Sources/UIKit/Tests/UIKitModuleTests.swift"],
                              capture_output=True, text=True, check=True, timeout=HANG_LIMIT)
        self.assertEqual(done.stdout, "Sources/UIKit/Tests/UIKitModuleTests.swift: merge: unspecified\n")


if __name__ == "__main__":
    unittest.main()
