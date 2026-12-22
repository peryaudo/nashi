#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of tools/lines-merge, the merge driver of conformance/quarantine.txt and
conformance/TARGET_AREAS.txt, run by `make check` (tools/check).

DriverTest hands the real driver three files, as git does. CommandTest runs the command --register
defines, with the driver failing in every way. RebaseTest rebases an item's worktree onto main, as
harness/land does, in a repository that holds this repository's .gitattributes.
"""
import os
import shlex
import shutil
import subprocess
import tempfile
import unittest
import sys

sys.path.append(os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
from hang_limit import HANG_LIMIT

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DRIVER = os.path.join(REPO, "tools", "lines-merge")
ATTRIBUTES = os.path.join(REPO, ".gitattributes")
KEY = "merge.nashi-lines.driver"
QUARANTINE = "conformance/quarantine.txt"
TARGETS = "conformance/TARGET_AREAS.txt"
HEAD = "# SPDX-License-Identifier: Apache-2.0\n# The areas.\n#\n# More.\n"


def lines(*names):
    return "".join(name + "\n" for name in names)


class DriverTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.dir = os.path.realpath(self.tmp.name)

    def put(self, name, content):
        path = os.path.join(self.dir, name)
        with open(path, "wb") as f:
            f.write(content if isinstance(content, bytes) else content.encode("utf-8"))
        return path

    def drive(self, base, ours, theirs, shown=TARGETS):
        """Runs the driver on the three contents; returns (exit status, what <ours> holds afterwards, stderr)."""
        paths = [self.put(name, content) for name, content in (("base", base), ("ours", ours), ("theirs", theirs))]
        proc = subprocess.run([DRIVER] + paths + ([shown] if shown else []), cwd=self.dir, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(proc.stdout, "")
        with open(paths[1], "rb") as f:
            after = f.read()
        for name, content in (("base", base), ("theirs", theirs)):
            with open(os.path.join(self.dir, name), "rb") as f:
                self.assertEqual(f.read(), content if isinstance(content, bytes) else content.encode("utf-8"), name + " was written to")
        self.assertEqual([n for n in os.listdir(self.dir) if n not in ("base", "ours", "theirs")], [], "the driver left a file behind")
        return proc.returncode, after.decode("utf-8", "surrogateescape"), proc.stderr

    def assertMerges(self, base, ours, theirs, expected):
        status, after, stderr = self.drive(base, ours, theirs)
        self.assertEqual((status, stderr), (0, ""))
        self.assertEqual(after, expected)

    def assertConflict(self, base, ours, theirs, *named):
        status, after, stderr = self.drive(base, ours, theirs)
        self.assertEqual(status, 1, stderr)
        self.assertEqual(after, ours, "a conflict must leave <ours> as it was")
        said = stderr.splitlines()
        self.assertEqual(len(said), len(named), stderr)
        for line, part in zip(said, named):
            self.assertTrue(line.startswith("lines-merge: %s: conflict: " % TARGETS), line)
            self.assertIn(part, line)

    def assertMalformed(self, base, ours, theirs, role, part):
        status, after, stderr = self.drive(base, ours, theirs)
        self.assertEqual(status, 2, stderr)
        self.assertEqual(after.encode("utf-8", "surrogateescape"), ours if isinstance(ours, bytes) else ours.encode("utf-8"))
        said = stderr.splitlines()
        self.assertEqual(len(said), 1, stderr)
        self.assertTrue(said[0].startswith("lines-merge: %s (%s, %s): " % (TARGETS, role, os.path.join(self.dir, role))), stderr)
        self.assertIn(part, said[0])

    # Appends

    def test_two_appends_keep_ours_then_theirs(self):
        self.assertMerges(HEAD + lines("A/a"), HEAD + lines("A/a", "A/b", "A/c"), HEAD + lines("A/a", "A/d"),
                          HEAD + lines("A/a", "A/b", "A/c", "A/d"))

    def test_appends_to_an_empty_list_keep_ours_then_theirs(self):
        self.assertMerges(HEAD, HEAD + lines("A/b"), HEAD + lines("A/c", "A/d"), HEAD + lines("A/b", "A/c", "A/d"))

    def test_a_line_theirs_added_in_the_middle_stays_after_the_line_it_follows(self):
        self.assertMerges(lines("a", "b", "c"), lines("a", "b", "c", "x"), lines("a", "y", "b", "c"), lines("a", "y", "b", "c", "x"))

    def test_a_line_theirs_added_at_the_top_goes_first(self):
        self.assertMerges(lines("a", "b"), lines("a", "b", "x"), lines("y", "a", "b"), lines("y", "a", "b", "x"))

    def test_a_line_theirs_added_after_a_line_ours_removed_follows_the_line_before(self):
        self.assertMerges(lines("a", "b", "c"), lines("a", "c"), lines("a", "b", "y", "c"), lines("a", "y", "c"))

    # Removal

    def test_a_line_theirs_removed_beside_an_append_of_ours_stays_removed(self):
        self.assertMerges(lines("a", "b", "c"), lines("a", "b", "c", "x"), lines("a", "c"), lines("a", "c", "x"))

    def test_a_line_ours_removed_beside_an_append_of_theirs_stays_removed(self):
        self.assertMerges(lines("a", "b", "c"), lines("a", "c"), lines("a", "b", "c", "y"), lines("a", "c", "y"))

    def test_a_line_both_removed_is_removed(self):
        self.assertMerges(lines("a", "b", "c"), lines("a", "c", "x"), lines("a", "c", "y"), lines("a", "c", "x", "y"))

    def test_lines_each_side_removed_are_all_removed(self):
        self.assertMerges(lines("a", "b", "c", "d"), lines("a", "c", "d"), lines("a", "b", "c"), lines("a", "c"))

    # The same line on both sides

    def test_the_same_line_added_on_both_sides_is_kept_once(self):
        self.assertMerges(lines("a"), lines("a", "x", "z"), lines("a", "y", "x"), lines("a", "x", "z", "y"))

    def test_the_same_append_on_both_sides_is_that_append(self):
        self.assertMerges(lines("a"), lines("a", "x"), lines("a", "x"), lines("a", "x"))

    def test_without_a_base_the_lines_of_both_sides_are_kept_once(self):
        self.assertMerges("", lines("a", "x"), lines("a", "y"), lines("a", "x", "y"))

    # Repeated lines

    def test_a_repeated_comment_line_theirs_left_alone_is_kept_as_ours_has_it(self):
        self.assertMerges(lines("# a", "#", "# b", "#", "A/a"), lines("# a", "#", "# b", "#", "# c", "A/a", "A/b"),
                          lines("# a", "#", "# b", "#", "A/a", "A/c"), lines("# a", "#", "# b", "#", "# c", "A/a", "A/b", "A/c"))

    def test_a_repeated_line_theirs_holds_another_number_of_times_is_a_conflict(self):
        self.assertConflict(lines("#", "a", "#"), lines("#", "a", "#", "x"), lines("#", "a", "#", "y", "#"),
                            'the line "#" appears more than once and theirs holds it 3 times, the base 2')

    def test_a_line_theirs_added_after_a_repeated_line_follows_that_occurrence(self):
        self.assertMerges(lines("# T", "#", "# P1", "#", "# P2", "A/a"), lines("# T", "#", "# P1", "#", "# P2", "A/a", "A/b"),
                          lines("# T", "#", "# P1", "#", "# P2a", "# P2", "A/a"),
                          lines("# T", "#", "# P1", "#", "# P2a", "# P2", "A/a", "A/b"))

    def test_theirs_rewriting_both_paragraphs_of_the_header_beside_an_append_of_ours_keeps_each_paragraph_in_place(self):
        head = lines("# SPDX-License-Identifier: Apache-2.0", "# Intro one.", "# Intro two.", "#", "# Format one.", "# Format two.", "#",
                     "# Rule one.", "# Rule two.")
        rewritten = lines("# SPDX-License-Identifier: Apache-2.0", "# Intro one.", "# Intro two.", "#", "# Format new one.",
                          "# Format new two.", "# Format new three.", "#", "# Rule new one.", "# Rule new two.")
        self.assertMerges(head + lines("A/a"), head + lines("A/a", "A/b"), rewritten + lines("A/a"), rewritten + lines("A/a", "A/b"))

    def test_a_line_theirs_added_after_a_repeated_line_ours_holds_another_number_of_times_is_a_conflict(self):
        self.assertConflict(lines("# a", "#", "# b", "#", "A/a"), lines("# a", "#", "# b", "#", "# c", "#", "A/a"),
                            lines("# a", "#", "# x", "# b", "#", "A/a"),
                            'theirs added the line "# x" after the line "#", which ours holds 3 times and theirs 2')

    def test_theirs_moving_a_repeated_line_is_a_conflict(self):
        self.assertConflict(lines("# a", "#", "# b", "#", "A/a"), lines("# a", "#", "# b", "#", "A/a", "A/b"),
                            lines("#", "# a", "# b", "#", "A/a"), "theirs moved lines the base holds")

    # Empty lines

    def test_an_append_after_an_empty_line_is_no_conflict(self):
        base = lines("# H", "", "A/a", "", "A/b", "", "A/c")
        self.assertMerges(base, lines("# H", "", "A/a", "A/x", "", "A/b", "", "A/c"), base + lines("", "A/y"),
                          lines("# H", "", "A/a", "A/x", "", "A/b", "", "A/c", "A/y"))
        self.assertMerges(base, base + lines("", "A/x"), base + lines("A/y"), base + lines("", "A/x", "A/y"))
        self.assertMerges(base, base + lines("", "A/x"), base + lines("", "", "A/y"), base + lines("", "A/x", "A/y"))

    def test_a_line_stays_in_its_group_when_the_empty_lines_differ(self):
        base = lines("A/a", "", "A/b", "", "A/c")
        self.assertMerges(base, base + lines("A/x"), lines("A/a", "A/y", "", "A/b", "", "", "A/c"),
                          lines("A/a", "A/y", "", "A/b", "", "A/c", "A/x"))
        self.assertMerges(base, base + lines("A/x"), lines("A/a", "A/c"), lines("A/a", "", "", "A/c", "A/x"))

    def test_a_line_stays_in_its_group_beside_a_line_ours_put_first_in_the_next(self):
        self.assertMerges(lines("A/a", "", "A/b", "", "A/c"), lines("A/a", "", "A/x", "A/b", "", "A/c"),
                          lines("A/a", "A/y", "", "A/b", "", "A/c"), lines("A/a", "A/y", "", "A/x", "A/b", "", "A/c"))

    def test_theirs_moving_lines_is_a_conflict_whatever_the_empty_lines(self):
        self.assertConflict(lines("a", "", "b", "", "c"), lines("a", "", "b", "", "c", "x"), lines("b", "a", "", "", "", "c"),
                            "theirs moved lines the base holds")

    # Order

    def test_theirs_moving_lines_is_a_conflict(self):
        self.assertConflict(lines("a", "b", "c"), lines("a", "b", "c", "x"), lines("b", "a", "c"),
                            "theirs moved lines the base holds")

    def test_ours_moving_lines_keeps_ours_order(self):
        self.assertMerges(lines("a", "b", "c"), lines("b", "a", "c"), lines("a", "b", "c", "y"), lines("b", "a", "c", "y"))

    def test_one_side_the_base_gives_the_other_side_whatever_it_did(self):
        self.assertMerges(lines("a", "b"), lines("a", "b"), lines("b", "b", "a"), lines("b", "b", "a"))
        self.assertMerges(lines("a", "b"), lines("b", "b", "a"), lines("a", "b"), lines("b", "b", "a"))

    # Inputs that are not lists of lines

    def test_a_last_line_without_its_newline_is_refused(self):
        self.assertMalformed(lines("a"), lines("a", "b"), "a\nc", "theirs", "the last line has no newline")
        self.assertMalformed("a", lines("a", "b"), lines("a"), "base", "the last line has no newline")

    def test_bytes_that_are_not_utf8_are_refused(self):
        self.assertMalformed(lines("a"), b"a\n\xff\n", lines("a"), "ours", "not UTF-8")

    def test_a_directory_or_a_symlink_is_refused_and_a_missing_file_fails(self):
        paths = [self.put(name, lines("a")) for name in ("base", "ours", "theirs")]
        os.unlink(paths[2])
        os.mkdir(paths[2])
        proc = subprocess.run([DRIVER] + paths, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(proc.returncode, 2, proc.stderr)
        self.assertIn("not a regular file", proc.stderr)
        os.rmdir(paths[2])
        os.symlink(paths[0], paths[2])
        proc = subprocess.run([DRIVER] + paths, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(proc.returncode, 2, proc.stderr)
        self.assertIn("not a regular file", proc.stderr)
        os.unlink(paths[2])
        proc = subprocess.run([DRIVER] + paths, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(proc.returncode, 3, proc.stderr)
        self.assertIn("cannot be read", proc.stderr)
        with open(paths[1]) as f:
            self.assertEqual(f.read(), lines("a"))

    def test_usage(self):
        for argv in ([], ["a", "b"], ["--x", "b", "c"], ["a", "b", "c", "d", "e"]):
            with self.subTest(argv=argv):
                proc = subprocess.run([DRIVER] + argv, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(proc.returncode, 2)
                self.assertTrue(proc.stderr.startswith("usage: tools/lines-merge "), proc.stderr)

    # The files of this repository

    def test_the_repository_names_the_driver_for_the_two_lists_only(self):
        paths = [QUARANTINE, TARGETS, "conformance/PASSING.txt", "x/conformance/quarantine.txt", "api-docs/Foundation.json"]
        proc = subprocess.run(["git", "-C", REPO, "check-attr", "-z", "merge", "--"] + paths, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        fields = proc.stdout.split("\0")
        self.assertEqual(dict(zip(fields[0::3], fields[2::3])), {
            QUARANTINE: "nashi-lines", TARGETS: "nashi-lines", "conformance/PASSING.txt": "unspecified",
            "x/conformance/quarantine.txt": "unspecified", "api-docs/Foundation.json": "nashi-api-docs"})

    def test_the_lists_of_this_repository_are_lists_the_driver_merges(self):
        for name in (QUARANTINE, TARGETS):
            with self.subTest(name):
                with open(os.path.join(REPO, name), "rb") as f:
                    raw = f.read()
                status, after, stderr = self.drive(raw, raw + b"Nashi/TestOnlyA\n", raw + b"Nashi/TestOnlyB\n")
                self.assertEqual((status, stderr), (0, ""))
                self.assertEqual(after.encode("utf-8"), raw + b"Nashi/TestOnlyA\nNashi/TestOnlyB\n")


class Fixture(unittest.TestCase):
    """A repository whose main holds the driver, this repository's .gitattributes, and both lists,
    with an item worktree."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        base = os.path.realpath(self.tmp.name)
        self.root = os.path.join(base, "re po's %A")
        self.item = os.path.join(self.root, ".worktrees", "item_a")
        self.env = {
            "PATH": os.environ["PATH"], "HOME": base, "LC_ALL": "C.UTF-8",
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid",
        }
        os.makedirs(os.path.join(self.root, "tools"))
        self.git(self.root, "init", "-q", "-b", "main")
        shutil.copy(DRIVER, os.path.join(self.root, "tools", "lines-merge"))
        shutil.copy(ATTRIBUTES, os.path.join(self.root, ".gitattributes"))
        self.write(self.root, ".gitignore", ".worktrees/\n")
        self.write(self.root, QUARANTINE, lines("A/a/p1 oracle: 3 runs did not agree", "A/a/p2 oracle: 3 runs did not agree"))
        self.write(self.root, TARGETS, HEAD + lines("A/a"))
        self.git(self.root, "add", "--", ".gitattributes", ".gitignore", "tools", "conformance")
        self.git(self.root, "commit", "-q", "-m", "base")
        self.git(self.root, "worktree", "add", "-q", "-b", "item/a", self.item, "main")

    def git(self, cwd, *args, ok=True):
        proc = subprocess.run(["git", "-C", cwd] + list(args), env=self.env, capture_output=True, text=True)
        if ok:
            self.assertEqual(proc.returncode, 0, "git %s: %s%s" % (" ".join(args), proc.stdout, proc.stderr))
        return proc

    def write(self, top, name, content):
        path = os.path.join(top, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write(content)

    def read(self, top, name):
        with open(os.path.join(top, name), encoding="utf-8") as f:
            return f.read()

    def commit(self, top, files):
        for name, content in files.items():
            self.write(top, name, content)
        self.git(top, "add", "--", *files)
        self.git(top, "commit", "-q", "-m", "change", "--", *files)

    def register(self):
        proc = subprocess.run([DRIVER, "--register"], cwd=self.item, env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((proc.returncode, proc.stdout, proc.stderr), (0, "", ""))


class CommandTest(Fixture):
    def test_register_names_the_root_s_driver_once_and_again_changes_nothing(self):
        self.register()
        self.register()
        held = self.git(self.item, "config", "--get-all", KEY).stdout.splitlines()
        tool = os.path.join(self.root, "tools", "lines-merge")
        self.assertEqual(held, ["%s %%O %%A %%B %%P || { s=$?; [ \"$s\" -eq 1 ] || s=129; exit \"$s\"; }" % shlex.quote(tool).replace("%", "%%")])

    def test_the_registered_command_passes_on_merged_and_conflict_and_answers_every_failure_with_129(self):
        self.register()
        command = self.git(self.root, "config", "--get", KEY).stdout.rstrip("\n")
        work = os.path.join(os.path.dirname(self.root), "work")
        os.makedirs(work)
        tool = os.path.join(self.root, "tools", "lines-merge")

        def run(base, ours, theirs):
            for name, content in (("O", base), ("A", ours), ("B", theirs)):
                if content is None:
                    if os.path.exists(os.path.join(work, name)):
                        os.unlink(os.path.join(work, name))
                else:
                    self.write(work, name, content)
            line = command.replace("%%", "\0").replace("%O", "O").replace("%A", "A").replace("%B", "B").replace("%P", TARGETS).replace("\0", "%")
            return subprocess.run(["sh", "-c", line], cwd=work, env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)

        cases = [
            ("merged", (lines("a"), lines("a", "b"), lines("a", "c")), 0, ""),
            ("conflict", (lines("a", "b"), lines("a", "b", "x"), lines("b", "a")), 1, "conflict: theirs moved"),
            ("malformed, the driver's 2", (lines("a"), lines("a", "b"), "a"), 129, "no newline"),
            ("unreadable, the driver's 3", (lines("a"), lines("a", "b"), None), 129, "cannot be read"),
        ]
        for name, files, status, said in cases:
            with self.subTest(case=name):
                proc = run(*files)
                self.assertEqual(proc.returncode, status, proc.stderr)
                self.assertIn(said, proc.stderr)
                self.assertEqual(self.read(work, "A"), lines("a", "b", "c") if status == 0 else files[1])
        with self.subTest(case="the driver cannot be run, the shell's 126"):
            os.chmod(tool, 0o644)
            self.assertEqual(run(lines("a"), lines("a", "b"), lines("a", "c")).returncode, 129)
            self.assertEqual(self.read(work, "A"), lines("a", "b"))
        with self.subTest(case="the driver is missing, the shell's 127"):
            os.unlink(tool)
            self.assertEqual(run(lines("a"), lines("a", "b"), lines("a", "c")).returncode, 129)
            self.assertEqual(self.read(work, "A"), lines("a", "b"))


class RebaseTest(Fixture):
    def assertClean(self, top):
        self.assertEqual(self.git(top, "status", "--porcelain", "--untracked-files=no").stdout, "")
        self.assertEqual(self.git(top, "ls-files", "--unmerged").stdout, "")

    def test_two_items_appending_to_both_lists_rebase_without_a_conflict(self):
        q, t = self.read(self.root, QUARANTINE), self.read(self.root, TARGETS)
        self.commit(self.item, {QUARANTINE: q + lines("A/b/p3 oracle: 3 runs did not agree"), TARGETS: t + lines("A/b")})
        self.commit(self.root, {QUARANTINE: q + lines("A/c/p4 oracle: 3 runs did not agree"), TARGETS: t + lines("A/c")})
        self.register()
        self.git(self.item, "rebase", "-q", "main")
        self.assertClean(self.item)
        self.assertEqual(self.read(self.item, QUARANTINE), q + lines("A/c/p4 oracle: 3 runs did not agree", "A/b/p3 oracle: 3 runs did not agree"))
        self.assertEqual(self.read(self.item, TARGETS), t + lines("A/c", "A/b"))

    def test_a_removal_on_main_beside_an_append_of_the_item_stays_removed(self):
        q = self.read(self.root, QUARANTINE)
        self.commit(self.item, {QUARANTINE: q + lines("A/b/p3 oracle: 3 runs did not agree")})
        self.commit(self.root, {QUARANTINE: lines("A/a/p2 oracle: 3 runs did not agree")})
        self.register()
        self.git(self.item, "rebase", "-q", "main")
        self.assertClean(self.item)
        self.assertEqual(self.read(self.item, QUARANTINE), lines("A/a/p2 oracle: 3 runs did not agree", "A/b/p3 oracle: 3 runs did not agree"))

    def test_without_the_driver_registered_the_appends_conflict(self):
        t = self.read(self.root, TARGETS)
        self.commit(self.item, {TARGETS: t + lines("A/b")})
        self.commit(self.root, {TARGETS: t + lines("A/c")})
        self.assertNotEqual(self.git(self.item, "rebase", "-q", "main", ok=False).returncode, 0)
        self.assertEqual(self.git(self.item, "diff", "--name-only", "--diff-filter=U").stdout, TARGETS + "\n")
        self.git(self.item, "rebase", "--abort")

    def test_a_failing_driver_fails_the_rebase_and_merges_nothing(self):
        t = self.read(self.root, TARGETS)
        self.commit(self.item, {TARGETS: t + lines("A/b")})
        self.commit(self.root, {TARGETS: t + "A/c"})  # a last line without its newline: the driver refuses it
        self.register()
        proc = self.git(self.item, "rebase", "-q", "main", ok=False)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("lines-merge: %s (ours" % TARGETS, proc.stderr + proc.stdout)
        self.assertNotEqual(self.read(self.item, TARGETS), t + "A/c" + lines("A/b"))
        self.git(self.item, "rebase", "--abort", ok=False)
        self.assertEqual(self.git(self.item, "show", "HEAD:" + TARGETS).stdout, t + lines("A/b"))


del Fixture  # a base class only: it has no tests of its own to load


if __name__ == "__main__":
    unittest.main()
