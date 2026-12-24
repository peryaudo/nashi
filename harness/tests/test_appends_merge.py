#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of tools/appends-merge, the merge driver of DECISIONS.md, THIRD_PARTY_NOTICES.md, NOTICE,
ThirdParty/swift-foundation/README.md and Tests/NashiBuildTests/test_build.py, run by `make check` (tools/check).

DriverTest hands the real driver three files, as git does, among them this repository's own four
files. CommandTest runs the command --register defines, with the driver failing in every way.
RebaseTest lands two items one after the other, as harness/land does (rebase onto main, then a
fast-forward of main), in a clone of this repository, and runs tools/license-check on the result.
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
DRIVER = os.path.join(REPO, "tools", "appends-merge")
KEY = "merge.nashi-appends.driver"
DECISIONS = "DECISIONS.md"
NOTICES = "THIRD_PARTY_NOTICES.md"
NOTICE = "NOTICE"
README = "ThirdParty/swift-foundation/README.md"
TESTS = "Tests/NashiBuildTests/test_build.py"
FILES = (DECISIONS, NOTICES, NOTICE, README)


def lines(*texts):
    return "".join(text + "\n" for text in texts)


def adr(number, word):
    return lines("", "## ADR-%04d — %s" % (number, word), "", "- 2026-12-08. The decision %s." % word)


def row(name):
    return "| %s | 1.0 | MIT | test-only | https://example.invalid/%s | Fixture of tools/appends-merge |\n" % (name, name)


def change(name):
    return lines("", "### `%s`" % name, "", "The change %s." % name, "", "Files changed: `Sources/FoundationEssentials/Date.swift`.")


CLASS = "class Fixture:\n"


def method(name):
    """A test method; two of them differ in their names alone."""
    return lines("    def test_%s(self):" % name, "        with scratch() as directory:", "            self.assertEqual(run('%s'), 0)" % name, "")


def notice_line(name):
    return lines("  %s, a fixture of tools/appends-merge (test only)." % name)


def at_end_of_table(text, added):
    """The text of THIRD_PARTY_NOTICES.md with the rows added after the last row of its table."""
    head, tail = text.split("\n\n## Files under a license of their own\n", 1)
    return head + "\n" + "".join(added).rstrip("\n") + "\n\n## Files under a license of their own\n" + tail


def after_first_paragraph_of_notice(text, added):
    head, tail = text.split("\n\n", 1)
    return head + "\n" + "".join(added).rstrip("\n") + "\n\n" + tail


def appended(name, text, word):
    """The file with one entry of the word appended where an item appends it."""
    if name == DECISIONS:
        return text + adr(9000 + sum(map(ord, word)), word)
    if name == NOTICES:
        return at_end_of_table(text, [row("fixture-" + word)])
    if name == NOTICE:
        return after_first_paragraph_of_notice(text, [notice_line("fixture-" + word)])
    return text + change("fixture-" + word)


def current(name):
    with open(os.path.join(REPO, name), encoding="utf-8") as f:
        return f.read()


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

    def drive(self, base, ours, theirs, shown=DECISIONS):
        """Runs the driver on the three contents; returns (exit status, what <ours> holds afterwards, stderr)."""
        paths = [self.put(name, content) for name, content in (("base", base), ("ours", ours), ("theirs", theirs))]
        proc = subprocess.run([DRIVER] + paths + ([shown] if shown else []), cwd=self.dir, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(proc.stdout, "")
        with open(paths[1], "rb") as f:
            after = f.read()
        return proc.returncode, after.decode("utf-8", "replace"), proc.stderr

    def assertMerged(self, base, ours, theirs, expected, shown=DECISIONS):
        self.assertEqual(self.drive(base, ours, theirs, shown), (0, expected, ""))

    def assertConflict(self, base, ours, theirs, said, shown=DECISIONS):
        status, after, stderr = self.drive(base, ours, theirs, shown)
        self.assertEqual(status, 1, stderr)
        self.assertIn("appends-merge: %s: conflict: %s" % (shown, said), stderr)
        self.assertIn("<<<<<<< ours\n", after)
        self.assertIn(">>>>>>> theirs\n", after)
        return after

    # Appends

    def test_two_adrs_appended_at_the_end_keep_ours_then_theirs_with_their_blank_lines(self):
        base = lines("# DECISIONS") + adr(1, "one")
        self.assertMerged(base, base + adr(2, "two"), base + adr(3, "three"), base + adr(2, "two") + adr(3, "three"))

    def test_two_rows_added_at_the_end_of_a_table_keep_both(self):
        base = lines("| Name | License |", "|---|---|", "| a | MIT |", "", "More.")
        ours = lines("| Name | License |", "|---|---|", "| a | MIT |", "| b | MIT |", "", "More.")
        theirs = lines("| Name | License |", "|---|---|", "| a | MIT |", "| c | MIT |", "", "More.")
        self.assertMerged(base, ours, theirs, lines("| Name | License |", "|---|---|", "| a | MIT |", "| b | MIT |", "| c | MIT |", "", "More."), NOTICES)

    def test_entries_appended_at_different_places_are_each_kept_in_place(self):
        base = lines("a", "", "b", "", "c")
        self.assertMerged(base, lines("a", "a2", "", "b", "", "c"), lines("a", "", "b", "", "c", "c2"), lines("a", "a2", "", "b", "", "c", "c2"), NOTICE)

    def test_a_change_beside_an_append_of_the_other_side_keeps_both(self):
        base = lines("# D") + adr(1, "one") + adr(2, "two")
        ours = base.replace("decision one", "decision one, amended")
        self.assertMerged(base, ours, base + adr(3, "three"), ours + adr(3, "three"))

    def test_the_same_append_on_both_sides_is_kept_once(self):
        base = lines("# D") + adr(1, "one")
        self.assertMerged(base, base + adr(2, "two"), base + adr(2, "two"), base + adr(2, "two"))

    def test_one_side_the_base_gives_the_other_side_whatever_it_did(self):
        base, other = lines("a", "b"), lines("x")
        self.assertMerged(base, base, other, other)
        self.assertMerged(base, other, base, other)

    def test_without_a_base_the_files_of_both_sides_are_kept_when_they_share_no_line(self):
        self.assertMerged("", lines("a"), lines("b"), lines("a", "b"), NOTICE)

    def test_the_four_files_of_this_repository_merge_two_appends(self):
        for name in FILES:
            with self.subTest(name):
                text = current(name)
                ours, theirs = appended(name, text, "ours"), appended(name, text, "theirs")
                status, after, stderr = self.drive(text, ours, theirs, name)
                self.assertEqual((status, stderr), (0, ""))
                both = appended(name, appended(name, text, "ours"), "theirs") if name in (DECISIONS, README) else None
                if name == NOTICES:
                    both = at_end_of_table(text, [row("fixture-ours"), row("fixture-theirs")])
                if name == NOTICE:
                    both = after_first_paragraph_of_notice(text, [notice_line("fixture-ours"), notice_line("fixture-theirs")])
                self.assertEqual(after, both)

    def test_two_readme_changes_that_end_with_one_file_line_keep_both(self):
        text = current(README)
        last = "`Sources/FoundationInternationalization/Calendar/Calendar_ICU.swift`."
        self.assertIn("\n" + last + "\n", text)
        one = lines("", "### `fixture-one`", "", "The change one.", "", "Files changed: `Sources/FoundationInternationalization/TimeZone/TimeZone_GMTICU.swift`,", last)
        two = lines("", "### `fixture-two`", "", "The change two.", "", "Files changed: `Sources/FoundationInternationalization/TimeZone/TimeZone_GMTICU.swift`,", last)
        self.assertMerged(text, text + one, text + two, text + one + two, README)

    def test_two_adrs_that_share_a_body_line_keep_both(self):
        base = lines("# D") + adr(1, "one")
        body = "- Shared: the same sentence in both."
        ours, theirs = adr(2, "two") + lines(body), adr(3, "three") + lines(body)
        self.assertMerged(base, base + ours, base + theirs, base + ours + theirs)

    def test_two_notice_entries_that_share_a_license_line_keep_both(self):
        text = current(NOTICE)
        license = "  SIL Open Font License 1.1, a fixture of tools/appends-merge."
        one = [lines("  fixture-one, Copyright the One authors.", license)]
        two = [lines("  fixture-two, Copyright the Two authors.", license)]
        self.assertMerged(text, after_first_paragraph_of_notice(text, one), after_first_paragraph_of_notice(text, two),
                          after_first_paragraph_of_notice(text, one + two), NOTICE)

    # Conflicts

    def test_both_sides_changing_the_same_line_is_a_conflict(self):
        base = lines("a", "b", "c")
        self.assertConflict(base, lines("a", "B1", "c"), lines("a", "B2", "c"), "both sides changed lines 2 to 2 of the base", NOTICE)

    def test_a_change_touching_an_insertion_of_the_other_side_is_a_conflict(self):
        base = lines("a", "b", "c")
        self.assertConflict(base, lines("a", "B", "c"), lines("a", "b", "x", "c"), "both sides changed lines 2 to 2 of the base", NOTICE)

    def test_two_adrs_of_one_number_are_a_conflict(self):
        base = lines("# D") + adr(1, "one")
        self.assertConflict(base, base + adr(2, "two"), base + adr(2, "deux"), 'the entry "## ADR-0002" would be held 2 times')

    def test_two_rows_of_one_name_are_a_conflict(self):
        base = lines("| Name | License |", "|---|---|", "| a | MIT |")
        self.assertConflict(base, base + lines("| b | MIT |"), base + lines("| b | ISC |"), 'the entry "| b |" would be held 2 times', NOTICES)

    def test_two_file_lines_of_one_file_and_kind_are_a_conflict(self):
        base = lines("- `Sources/A.swift`: cites without adapting: `swiftlang/swift`")
        self.assertConflict(base, base + lines("- `Sources/B.swift`: cites without adapting: `swiftlang/swift`"),
                            base + lines("- `Sources/B.swift`: cites without adapting: `apple/swift`"),
                            'the entry "- `Sources/B.swift`: cites without adapting" would be held 2 times', NOTICES)

    def test_two_changes_of_one_name_are_a_conflict(self):
        base = lines("# R")
        self.assertConflict(base, base + change("x"), base + change("x").replace("The change", "A change"), 'the entry "### `x`" would be held 2 times', README)

    def test_insertions_at_one_place_of_a_file_without_names_that_begin_with_one_line_are_a_conflict(self):
        base = lines("a")
        self.assertConflict(base, lines("a", "", "same", "b"), lines("a", "", "same", "c"),
                            'both sides inserted lines after line 1 of the base that begin with the line "same"', NOTICE)

    def test_a_name_ours_already_held_twice_is_not_taken_for_a_new_conflict(self):
        base = lines("# D") + adr(1, "one") + adr(1, "uno")
        self.assertMerged(base, base + adr(2, "two"), base + adr(3, "three"), base + adr(2, "two") + adr(3, "three"))

    def test_another_path_has_no_names(self):
        base = lines("# D")
        self.assertMerged(base, base + adr(2, "two"), base + adr(2, "deux"), base + adr(2, "two") + adr(2, "deux"), "docs/x.md")

    # One side's text holds the other's whole

    def assertBothWays(self, base, shorter, longer, shown=DECISIONS):
        self.assertMerged(base, shorter, longer, longer, shown)
        self.assertMerged(base, longer, shorter, longer, shown)

    def test_an_insertion_that_holds_the_other_s_insertion_whole_is_taken(self):
        base = lines("# D") + adr(1, "one")
        self.assertBothWays(base, base + adr(2, "two"), base + adr(2, "two") + adr(3, "three"))
        self.assertBothWays(base, base + adr(2, "two"), base + adr(9, "nine") + adr(2, "two") + adr(3, "three"))

    def test_a_line_extended_by_one_side_and_further_by_the_other_takes_the_longer(self):
        base = lines("- Not verified: nothing.")
        self.assertBothWays(base, lines("- Not verified: nothing was run."), lines("- Not verified: nothing was run. Nor built."), NOTICE)

    def test_a_line_the_longer_text_holds_within_one_of_its_lines_is_taken(self):
        base = lines("x", "old", "y")
        self.assertBothWays(base, lines("x", "kept", "y"), lines("x", "it is kept here", "y"), NOTICE)

    def test_a_text_of_lines_that_ends_and_starts_within_longer_lines_is_held(self):
        base = lines("x", "old", "y")
        self.assertBothWays(base, lines("x", "one", "two", "y"), lines("x", "and one", "two, three", "y"), NOTICE)

    def test_a_part_of_a_word_or_of_a_number_is_not_held(self):
        for name, one, other in (("number", "version 1", "version 10"), ("decimal", "version 1", "version 1.5"),
                                 ("word", "the cat", "the category"), ("start of a word", "able", "unable")):
            with self.subTest(name):
                self.assertConflict(lines("x", "old"), lines("x", one), lines("x", other), "both sides changed lines 2 to 2 of the base", NOTICE)

    def test_lines_the_other_holds_apart_or_in_another_order_are_not_held(self):
        for name, other in (("apart", ("p", "x", "q")), ("turned", ("q", "p"))):
            with self.subTest(name):
                self.assertConflict(lines("old"), lines("p", "q"), lines(*other), "both sides changed lines 1 to 1 of the base", NOTICE)

    def test_a_removal_against_a_change_is_a_conflict(self):
        base = lines("a", "b", "c")
        self.assertConflict(base, lines("a", "c"), lines("a", "B", "c"), "both sides changed lines 2 to 2 of the base", NOTICE)
        self.assertConflict(base, lines("a", "", "c"), lines("a", "B", "", "c"), "both sides changed lines 2 to 2 of the base", NOTICE)

    def test_a_line_one_side_removed_and_the_longer_text_keeps_is_a_conflict(self):
        base = lines("p", "a", "b", "q")
        self.assertConflict(base, lines("p", "a", "q"), lines("p", "a", "b", "c", "q"), "both sides changed", NOTICE)

    def test_a_longer_text_that_holds_the_name_of_an_entry_twice_is_still_a_conflict(self):
        base = lines("# D") + adr(1, "one")
        self.assertConflict(base, base + adr(2, "two"), base + adr(2, "two") + adr(2, "deux"), 'the entry "## ADR-0002" would be held 2 times')

    # The conflicts of SwiftUI/NamedSystemFonts, rebuilt from the branch's rebases (ADR-0340)

    def test_the_conflicts_of_the_named_system_fonts_rebases_still_stop(self):
        """Each time main had appended entries behind the base's last one, and the item had
        rewritten the heading of its own entry there: neither text holds the other."""
        old = "## ADR-0329 — Zen Maru Gothic stands for Hiragino Maru Gothic asked for by name"
        new = "## ADR-0329 — M PLUS Rounded 1c stands for Hiragino Maru Gothic asked for by name"
        base = lines("# D") + adr(1, "one") + lines("", old, "", "- Purpose: draw a font of iOS.")
        mains = {"onto 29e4a0c5c0": ("0331", "0333", "0335", "0334"), "onto 708104792b": ("0324",),
                 "onto 2e4ac24990": ("0332",), "onto 3428653a25": ("0337", "0339")}
        for name, numbers in mains.items():
            with self.subTest(name):
                added = "".join(lines("", "## ADR-%s — Main's" % n, "", "- Purpose: main's.") for n in numbers)
                ours = base.replace("\n" + old, added + "\n" + old)
                self.assertNotEqual(ours, base)
                after = self.assertConflict(base, ours, base.replace(old, new), "both sides changed lines")
                self.assertIn(new, after)

    def test_an_entry_the_planner_extended_while_an_item_appended_behind_it_stops(self):
        base = lines("# D") + adr(1, "one")
        ours = base.replace("decision one.", "decision one. Added later.")
        self.assertConflict(base, ours, base + adr(2, "two"), "both sides changed lines")

    # Inputs that are not such files

    def test_a_last_line_without_its_newline_is_refused(self):
        status, after, stderr = self.drive(lines("a"), lines("a", "b"), "a\nc")
        self.assertEqual((status, after), (2, lines("a", "b")))
        self.assertIn("the last line has no newline", stderr)

    def test_bytes_that_are_not_utf8_are_refused(self):
        status, after, stderr = self.drive(lines("a"), b"a\n\xff\n", lines("a", "c"))
        self.assertEqual(status, 2)
        self.assertIn("not UTF-8", stderr)

    def test_a_directory_a_symlink_or_a_fifo_is_refused_and_a_missing_file_fails(self):
        target = self.put("target", lines("a"))
        for kind in ("directory", "symlink", "fifo", "missing"):
            with self.subTest(kind=kind):
                path = os.path.join(self.dir, "theirs-" + kind)
                if kind == "directory":
                    os.mkdir(path)
                elif kind == "symlink":
                    os.symlink(target, path)
                elif kind == "fifo":
                    os.mkfifo(path)
                ours = self.put("ours", lines("a", "b"))
                proc = subprocess.run([DRIVER, target, ours, path, DECISIONS], capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(proc.returncode, 3 if kind == "missing" else 2, proc.stderr)
                self.assertIn("cannot be read" if kind == "missing" else "not a regular file", proc.stderr)
                with open(ours, encoding="utf-8") as f:
                    self.assertEqual(f.read(), lines("a", "b"))

    def test_usage(self):
        for argv in ([], ["a", "b"], ["--x", "b", "c"], ["a", "b", "c", "d", "e"]):
            with self.subTest(argv=argv):
                proc = subprocess.run([DRIVER] + argv, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(proc.returncode, 2)
                self.assertTrue(proc.stderr.startswith("usage: tools/appends-merge "), proc.stderr)

    # The test file

    def test_two_test_methods_added_at_one_place_keep_both_though_they_share_lines(self):
        base = CLASS + method("first") + method("last")
        ours = CLASS + method("first") + method("fields") + method("last")
        theirs = CLASS + method("first") + method("effects") + method("last")
        self.assertMerged(base, ours, theirs, CLASS + method("first") + method("fields") + method("effects") + method("last"), TESTS)

    def test_a_test_method_of_one_name_added_twice_is_a_conflict(self):
        base = CLASS + method("first") + method("last")
        ours = CLASS + method("first") + method("fields") + method("last")
        self.assertConflict(base, ours, ours.replace("run('fields')", "run('other')"),
                            'the entry "    def test_fields" would be held 2 times', TESTS)

    def test_two_changes_of_one_line_of_a_test_are_a_conflict_though_one_holds_the_other(self):
        base = CLASS + method("first")
        ours = base.replace("self.assertEqual(run('first'), 0)", "self.assertEqual(run('first'), 1)")
        theirs = base.replace("self.assertEqual(run('first'), 0)", "self.assertEqual(run('first'), 1) if slow else None")
        self.assertConflict(base, ours, theirs, "both sides changed lines 4 to 4 of the base", TESTS)

    def test_a_merged_test_file_that_is_no_python_is_a_conflict(self):
        base = lines("if ready():", "    go()")
        ours, theirs = base + lines("else:", "    wait()"), base + lines("# Neither:", "else:", "    stop()")
        self.assertConflict(base, ours, theirs, "the merged file is not valid Python: ", TESTS)

    def test_the_test_file_of_the_repository_takes_two_methods_at_one_place(self):
        text = current(TESTS)
        head, tail = text.split("    def test_", 1)
        tail = "    def test_" + tail
        self.assertMerged(text, head + method("fixture_a") + tail, head + method("fixture_b") + tail,
                          head + method("fixture_a") + method("fixture_b") + tail, TESTS)

    def test_the_repository_names_the_driver_for_the_test_file_alone_of_its_directory(self):
        proc = subprocess.run(["git", "-C", REPO, "check-attr", "merge", "--", TESTS, "Tests/NashiBuildTests/test_xcodeproj.py"], capture_output=True, text=True)
        self.assertEqual(proc.stdout, "%s: merge: nashi-appends\nTests/NashiBuildTests/test_xcodeproj.py: merge: unspecified\n" % TESTS)

    # The attributes of this repository

    def test_the_repository_names_the_driver_for_the_four_files_only(self):
        others = ["docs/DECISIONS.md", "ThirdParty/objc4/NOTICE", "ThirdParty/swift-collections/README.md", "README.md", "conformance/quarantine.txt"]
        proc = subprocess.run(["git", "-C", REPO, "check-attr", "-z", "merge", "--"] + list(FILES) + others, capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        fields = proc.stdout.split("\0")
        expected = dict((name, "nashi-appends") for name in FILES)
        expected.update((name, "unspecified") for name in others[:-1])
        expected["conformance/quarantine.txt"] = "nashi-lines"
        self.assertEqual(dict(zip(fields[0::3], fields[2::3])), expected)

    def test_setup_registers_the_driver(self):
        with open(os.path.join(REPO, "tools", "setup"), encoding="utf-8") as f:
            self.assertIn("\ntools/appends-merge --register || miss ", f.read())


class Fixture(unittest.TestCase):
    """A repository whose main holds the four files, .gitattributes and the driver of the working
    tree, with two item worktrees; with FULL, it is a clone of this repository at its HEAD with
    those files committed on top, so that tools/license-check can read the whole tree."""

    FULL = False

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        base = os.path.realpath(self.tmp.name)
        self.root = os.path.join(base, "re po's %A")
        self.env = {
            "PATH": os.environ["PATH"], "HOME": base, "LC_ALL": "C.UTF-8",
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid",
        }
        if self.FULL:
            head = subprocess.run(["git", "-C", REPO, "rev-parse", "HEAD"], capture_output=True, text=True)
            self.assertEqual(head.returncode, 0, head.stderr)
            self.git(base, "clone", "-q", "--shared", "--no-checkout", REPO, self.root)
            self.git(self.root, "checkout", "-q", "-B", "main", head.stdout.strip())
        else:
            os.makedirs(self.root)
            self.git(self.root, "init", "-q", "-b", "main")
        for directory in ("tools", os.path.dirname(README)):
            os.makedirs(os.path.join(self.root, directory), exist_ok=True)
        for name in FILES + (".gitattributes", "tools/appends-merge"):
            shutil.copy(os.path.join(REPO, name), os.path.join(self.root, name))
        names = FILES + (".gitattributes", "tools/appends-merge")
        self.git(self.root, "add", "--", *names)
        # A clone of a HEAD that already holds the working tree's files has nothing to commit.
        if self.git(self.root, "status", "--porcelain", "--", *names).stdout:
            self.git(self.root, "commit", "-q", "-m", "change", "--", *names)
        self.assertEqual(self.git(self.root, "status", "--porcelain", "--", *names).stdout, "")
        self.items = [os.path.join(base, "item_" + name) for name in ("a", "b")]
        for name, path in zip(("a", "b"), self.items):
            self.git(self.root, "worktree", "add", "-q", "-b", "item/" + name, path, "main")

    def git(self, cwd, *args, ok=True):
        proc = subprocess.run(["git", "-C", cwd] + list(args), env=self.env, capture_output=True, text=True)
        if ok:
            self.assertEqual(proc.returncode, 0, "git %s: %s%s" % (" ".join(args), proc.stdout, proc.stderr))
        return proc

    def read(self, top, name):
        with open(os.path.join(top, name), encoding="utf-8") as f:
            return f.read()

    def write(self, top, name, content):
        with open(os.path.join(top, name), "w", encoding="utf-8") as f:
            f.write(content)

    def commit(self, top, names):
        self.git(top, "add", "--", *names)
        self.git(top, "commit", "-q", "-m", "change", "--", *names)

    def register(self):
        proc = subprocess.run([os.path.join(self.root, "tools", "appends-merge"), "--register"], cwd=self.items[0], env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((proc.returncode, proc.stdout, proc.stderr), (0, "", ""))

    def append_all(self, top, word):
        for name in FILES:
            self.write(top, name, appended(name, self.read(top, name), word))
        self.commit(top, FILES)

    def land(self, item):
        """What harness/land does: rebase the item onto main, then fast-forward main to it."""
        proc = self.git(item, "rebase", "-q", "main", ok=False)
        if proc.returncode == 0:
            self.git(self.root, "merge", "-q", "--ff-only", self.git(item, "rev-parse", "HEAD").stdout.strip())
        return proc


class CommandTest(Fixture):
    def test_register_names_the_root_s_driver_once_and_again_changes_nothing(self):
        self.register()
        self.register()
        held = self.git(self.items[1], "config", "--get-all", KEY).stdout.splitlines()
        tool = os.path.join(self.root, "tools", "appends-merge")
        self.assertEqual(held, ["%s %%O %%A %%B %%P || { s=$?; [ \"$s\" -eq 1 ] || s=129; exit \"$s\"; }" % shlex.quote(tool).replace("%", "%%")])

    def test_the_registered_command_passes_on_merged_and_conflict_and_answers_every_failure_with_129(self):
        self.register()
        command = self.git(self.root, "config", "--get", KEY).stdout.rstrip("\n")
        work = os.path.join(os.path.dirname(self.root), "work")
        os.makedirs(work)
        tool = os.path.join(self.root, "tools", "appends-merge")

        def run(base, ours, theirs):
            for name, content in (("O", base), ("A", ours), ("B", theirs)):
                if content is None:
                    if os.path.exists(os.path.join(work, name)):
                        os.unlink(os.path.join(work, name))
                else:
                    self.write(work, name, content)
            line = command.replace("%%", "\0").replace("%O", "O").replace("%A", "A").replace("%B", "B").replace("%P", NOTICE).replace("\0", "%")
            return subprocess.run(["sh", "-c", line], cwd=work, env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)

        cases = [
            ("merged", (lines("a"), lines("a", "b"), lines("a", "c")), 0, "", lines("a", "b", "c")),
            ("conflict", (lines("a"), lines("x"), lines("y")), 1, "conflict: both sides changed", None),
            ("malformed, the driver's 2", (lines("a"), lines("a", "b"), "a"), 129, "no newline", lines("a", "b")),
            ("unreadable, the driver's 3", (lines("a"), lines("a", "b"), None), 129, "cannot be read", lines("a", "b")),
        ]
        for name, files, status, said, after in cases:
            with self.subTest(case=name):
                proc = run(*files)
                self.assertEqual(proc.returncode, status, proc.stderr)
                self.assertIn(said, proc.stderr)
                if after is None:
                    self.assertIn("<<<<<<< ours\n", self.read(work, "A"))
                else:
                    self.assertEqual(self.read(work, "A"), after)
        with self.subTest(case="the driver cannot be run, the shell's 126"):
            os.chmod(tool, 0o644)
            self.assertEqual(run(lines("a"), lines("a", "b"), lines("a", "c")).returncode, 129)
            self.assertEqual(self.read(work, "A"), lines("a", "b"))
        with self.subTest(case="the driver is missing, the shell's 127"):
            os.unlink(tool)
            self.assertEqual(run(lines("a"), lines("a", "b"), lines("a", "c")).returncode, 129)
            self.assertEqual(self.read(work, "A"), lines("a", "b"))


class LicenseCheckTest(Fixture):
    FULL = True

    def test_two_items_appending_to_the_four_files_land_one_after_the_other_and_pass_the_license_check(self):
        before = {name: self.read(self.root, name) for name in FILES}
        self.append_all(self.items[0], "a")
        self.append_all(self.items[1], "b")
        self.register()
        self.assertEqual(self.land(self.items[0]).returncode, 0)
        proc = self.land(self.items[1])
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertEqual(self.git(self.root, "status", "--porcelain", "--untracked-files=no").stdout, "")
        for name in FILES:
            with self.subTest(name):
                self.assertEqual(self.read(self.root, name), appended(name, appended(name, before[name], "a"), "b") if name in (DECISIONS, README) else
                                 at_end_of_table(before[name], [row("fixture-a"), row("fixture-b")]) if name == NOTICES else
                                 after_first_paragraph_of_notice(before[name], [notice_line("fixture-a"), notice_line("fixture-b")]))
        check = subprocess.run([os.path.join(REPO, "tools", "license-check"), "--root", self.root], env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(check.returncode, 0, check.stdout[-3000:] + check.stderr[-3000:])

class RebaseTest(Fixture):
    def test_without_the_driver_registered_the_appends_conflict(self):
        self.append_all(self.items[0], "a")
        self.append_all(self.items[1], "b")
        self.assertEqual(self.land(self.items[0]).returncode, 0)
        self.assertNotEqual(self.land(self.items[1]).returncode, 0)
        unmerged = self.git(self.items[1], "diff", "--name-only", "--diff-filter=U").stdout.split()
        self.assertEqual(sorted(unmerged), sorted(FILES))
        self.git(self.items[1], "rebase", "--abort")

    def test_two_items_that_took_one_adr_number_conflict_on_it(self):
        text = self.read(self.root, DECISIONS)
        for item, word in zip(self.items, ("a", "b")):
            self.write(item, DECISIONS, text + adr(9500, word))
            self.commit(item, (DECISIONS,))
        self.register()
        self.assertEqual(self.land(self.items[0]).returncode, 0)
        proc = self.land(self.items[1])
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn('conflict: the entry "## ADR-9500" would be held 2 times', proc.stdout + proc.stderr)
        self.git(self.items[1], "rebase", "--abort")


del Fixture  # a base class only: it has no tests of its own to load


if __name__ == "__main__":
    unittest.main()
