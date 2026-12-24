#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of tools/thirdparty-similarity, run by `make check` (tools/check). The files of
thirdparty_similarity/ are Nashi's own; each test puts them in a repository of its own, below
Sources/ or ThirdParty/. One test judges all of this tree,
so that a limit main does not meet fails."""
from collections import Counter
from contextlib import redirect_stderr, redirect_stdout
import importlib.machinery
import importlib.util
import os
import random
import re
from io import StringIO
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.dont_write_bytecode = True
TESTS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(TESTS))
FIXTURES = os.path.join(TESTS, "thirdparty_similarity")
TOOL = os.path.join(ROOT, "tools", "thirdparty-similarity")
CHECK = os.path.join(ROOT, "tools", "check")


def load(path):
    loader = importlib.machinery.SourceFileLoader(os.path.basename(path).replace("-", "_"), path)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    loader.exec_module(module)
    return module


tool = load(TOOL)
STEPS, TEXT = tool.READINGS


def fixture(name):
    with open(os.path.join(FIXTURES, name), encoding="utf-8") as file:
        return file.read()


def steps(text, swift):
    return tool.read_steps(tool.lex(text, swift), text, swift, {}).tokens


class Repository(unittest.TestCase):
    """A repository with the two files of another project below ThirdParty/ on main, and a branch."""

    def setUp(self):
        made = tempfile.TemporaryDirectory()
        self.addCleanup(made.cleanup)
        self.root = os.path.join(os.path.realpath(made.name), "re po")
        self.env = {
            "PATH": os.environ["PATH"], "HOME": made.name, "LC_ALL": "C.UTF-8", "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid", "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid"}
        os.mkdir(self.root)
        self.git("init", "-q", "-b", "main")
        self.put("ThirdParty/intervals/interval-list.mm", fixture("interval-list.mm"))
        self.put("ThirdParty/wrap/Sources/LineWrapper.swift", fixture("LineWrapper.swift"))
        self.put("Sources/Own/Kept.swift", fixture("OwnWay.swift"))

    def branch(self):
        """Commits what is there on main and starts the change."""
        self.commit()
        self.git("checkout", "-q", "-b", "item/x")

    def commit(self):
        self.git("add", "--", "Sources", "ThirdParty")
        self.git("commit", "-q", "-m", "x")

    def git(self, *arguments):
        done = subprocess.run(["git", "-C", self.root] + list(arguments), env=self.env, capture_output=True, text=True)
        self.assertEqual(done.returncode, 0, done.stderr)

    def put(self, path, text):
        full = os.path.join(self.root, path)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        with open(full, "w", encoding="utf-8") as file:
            file.write(text)

    def run_tool(self, *arguments, **environment):
        return subprocess.run([sys.executable, "-B", TOOL] + list(arguments), cwd=self.root, env=dict(self.env, **environment), capture_output=True, text=True)

    def assert_passes(self, files):
        done = self.run_tool()
        self.assertEqual((done.returncode, done.stdout, done.stderr), (0, "thirdparty-similarity: ok (%d files of Sources/, 2 of ThirdParty/)\n" % files, ""))

    def assert_fails(self, *expected):
        """Fails with one line for each (file, file of ThirdParty/, reading), and returns the shares."""
        done = self.run_tool()
        self.assertEqual((done.returncode, done.stderr), (1, ""), done.stdout)
        said = done.stdout.splitlines()
        self.assertIn("ThirdParty/<project>/", said.pop())
        matches = [re.fullmatch(r"thirdparty-similarity: (.+):\d+-\d+ and (.+):\d+-\d+ have (\d+)% of their (\w+) in common \(limit \d+%\)", line) for line in said]
        self.assertNotIn(None, matches, done.stdout)
        self.assertEqual([match.group(1, 2, 4) for match in matches], list(expected))
        return [int(match.group(3)) for match in matches]

    def assert_cannot_run(self, message):
        done = self.run_tool()
        self.assertEqual((done.returncode, done.stdout), (2, ""))
        self.assertRegex(done.stderr, r"\Athirdparty-similarity: " + message)


class FixtureTest(Repository):
    def test_a_function_written_again_step_for_step_fails(self):
        self.branch()
        self.put("Sources/Own/StepForStep.swift", fixture("StepForStep.swift"))
        share, = self.assert_fails(("Sources/Own/StepForStep.swift", "ThirdParty/intervals/interval-list.mm", "steps"))
        self.assertGreaterEqual(share, 90)

    def test_a_function_with_its_names_changed_fails(self):
        self.branch()
        self.put("Sources/Own/NamesChanged.swift", fixture("NamesChanged.swift"))
        shares = self.assert_fails(("Sources/Own/NamesChanged.swift", "ThirdParty/wrap/Sources/LineWrapper.swift", "steps"),
                                   ("Sources/Own/NamesChanged.swift", "ThirdParty/wrap/Sources/LineWrapper.swift", "text"))
        self.assertEqual(shares[1], 100)

    def test_the_lines_named_are_those_of_the_function(self):
        self.branch()
        self.put("Sources/Own/NamesChanged.swift", fixture("NamesChanged.swift"))
        line = [line for line in self.run_tool().stdout.splitlines() if "their text" in line][0]
        first, last, other_first, other_last = map(int, re.search(r":(\d+)-(\d+) and .*?:(\d+)-(\d+) have", line).groups())
        ours, theirs = fixture("NamesChanged.swift").splitlines(), fixture("LineWrapper.swift").splitlines()
        start, end = next(i for i, text in enumerate(ours, 1) if "func breakUp" in text), next(i for i, text in enumerate(ours, 1) if "return rows" in text)
        self.assertTrue(start <= first < last <= end, line)
        start, end = next(i for i, text in enumerate(theirs, 1) if "func wrap" in text), next(i for i, text in enumerate(theirs, 1) if "return lines" in text)
        self.assertTrue(start <= other_first < other_last <= end, line)

    def test_the_same_job_by_other_steps_passes(self):
        self.branch()
        self.put("Sources/Own/OwnWay.swift", fixture("OwnWay.swift"))
        self.assert_passes(1)

    def test_a_copy_inside_a_long_file_fails(self):
        self.branch()
        own = fixture("OwnWay.swift")
        self.put("Sources/Own/Long.swift", own * 20 + fixture("StepForStep.swift") + own * 20)
        self.assert_fails(("Sources/Own/Long.swift", "ThirdParty/intervals/interval-list.mm", "steps"))

    def test_the_same_input_gives_the_same_answer(self):
        self.branch()
        for name in ("NamesChanged.swift", "StepForStep.swift", "OwnWay.swift"):
            self.put("Sources/Own/" + name, fixture(name))
        for mode, status in (((), 1), (("--shares",), 0)):
            answers = [(done.returncode, done.stdout, done.stderr) for done in (self.run_tool(*mode, PYTHONHASHSEED=seed) for seed in ("0", "1", "2", "77"))]
            self.assertEqual(answers[0][0], status)
            self.assertIn("StepForStep.swift", answers[0][1])
            self.assertEqual(answers, answers[:1] * 4)


class ChangeTest(Repository):
    COPY = ("Sources/Own/Copy.swift", "ThirdParty/intervals/interval-list.mm", "steps")

    def test_a_file_the_change_leaves_alone_is_not_judged(self):
        self.put("Sources/Own/Copy.swift", fixture("StepForStep.swift"))
        self.branch()
        self.put("Sources/Own/Other.swift", "let a = 1\n")
        self.assert_passes(1)
        self.assertEqual(self.run_tool("--all").returncode, 1)

    def test_no_change_passes(self):
        self.branch()
        self.assert_passes(0)

    def test_a_committed_a_modified_and_a_moved_file_are_judged(self):
        self.put("Sources/Own/Copy.swift", fixture("StepForStep.swift"))
        self.branch()
        self.put("Sources/Own/Copy.swift", fixture("StepForStep.swift") + "// more\n")
        self.assert_fails(self.COPY)
        self.commit()
        self.assert_fails(self.COPY)
        self.git("checkout", "-q", "main")
        self.git("checkout", "-q", "-b", "item/y")
        self.git("mv", "Sources/Own/Copy.swift", "Sources/Own/Moved.swift")
        self.assert_fails(("Sources/Own/Moved.swift",) + self.COPY[1:])

    def test_a_deleted_file_is_not_judged(self):
        self.put("Sources/Own/Copy.swift", fixture("StepForStep.swift"))
        self.branch()
        os.remove(os.path.join(self.root, "Sources/Own/Copy.swift"))
        self.assert_passes(0)

    def test_a_change_of_thirdparty_judges_every_file(self):
        self.put("Sources/Own/Copy.swift", fixture("StepForStep.swift"))
        os.remove(os.path.join(self.root, "ThirdParty/intervals/interval-list.mm"))
        self.branch()
        self.put("ThirdParty/intervals/interval-list.mm", fixture("interval-list.mm"))
        self.assert_fails(self.COPY)

    def test_a_file_outside_sources_is_not_judged(self):
        self.branch()
        self.put("docs/Copy.swift", fixture("StepForStep.swift"))
        self.assert_passes(0)


class EntryTest(Repository):
    def test_the_kind_of_name_does_not_hide_a_file(self):
        self.branch()
        for path in ("Sources/Own/.Hidden.swift", "Sources/Own/A B\né.SWIFT"):
            with self.subTest(path=path):
                self.put(path, fixture("StepForStep.swift"))
                done = self.run_tool()
                self.assertEqual(done.returncode, 1)
                self.assertIn(path, done.stdout)
                os.remove(os.path.join(self.root, path))

    def test_a_file_of_no_known_language_is_judged(self):
        self.branch()
        self.put("Sources/Own/intervals.txt", fixture("interval-list.mm"))
        self.assert_fails(("Sources/Own/intervals.txt",) + ChangeTest.COPY[1:], ("Sources/Own/intervals.txt", ChangeTest.COPY[1], "text"))

    def test_a_link_is_judged_by_what_it_leads_to(self):
        self.branch()
        link = os.path.join(self.root, "Sources/Own/Link.mm")
        os.symlink("../../ThirdParty/intervals/interval-list.mm", link)
        self.assert_fails(("Sources/Own/Link.mm",) + ChangeTest.COPY[1:], ("Sources/Own/Link.mm", ChangeTest.COPY[1], "text"))
        for target in ("nowhere.mm", "../Own"):
            with self.subTest(target=target):
                os.remove(link)
                os.symlink(target, link)
                self.assert_cannot_run("Sources/Own/Link.mm is not a file$")

    def test_what_is_no_file_stops_the_check(self):
        self.branch()
        self.put("Sources/Own/Other.swift", "let a = 1\n")
        path = os.path.join(self.root, "ThirdParty/intervals/interval-list.mm")
        os.remove(path)
        os.mkfifo(path)
        self.assert_cannot_run("ThirdParty/intervals/interval-list.mm is not a file$")

    def test_bytes_that_are_no_text_are_read(self):
        self.branch()
        with open(os.path.join(self.root, "Sources/Own/Bytes.swift"), "wb") as file:
            file.write(b"\xff\xfe\x00 \"" + fixture("StepForStep.swift").encode())
        self.assert_fails(("Sources/Own/Bytes.swift",) + ChangeTest.COPY[1:])

    def test_nothing_to_compare_with_stops_the_check(self):
        self.branch()
        shutil.rmtree(os.path.join(self.root, "ThirdParty"))
        self.assert_cannot_run("no file under ThirdParty/")

    def test_a_repository_without_main_stops_the_check(self):
        self.branch()
        self.git("branch", "-D", "main")
        self.assert_cannot_run("git merge-base: ")

    def test_a_place_that_is_no_repository_stops_the_check(self):
        shutil.rmtree(os.path.join(self.root, ".git"))
        done = self.run_tool()
        self.assertEqual((done.returncode, done.stdout), (2, ""))
        self.assertIn("thirdparty-similarity: ", done.stderr)

    def test_unknown_arguments_are_refused(self):
        for arguments in (["--bogus"], ["--all", "--shares"], ["Sources/Own/Kept.swift"]):
            with self.subTest(arguments=arguments):
                done = self.run_tool(*arguments)
                self.assertEqual((done.returncode, done.stdout), (2, ""))
                self.assertIn("usage: ", done.stderr)


class MeasureTest(unittest.TestCase):
    @staticmethod
    def sequence(first, count):
        """`count` tokens that are all different."""
        return "".join(chr(0x4E00 + first + i) for i in range(count))

    def share(self, ours, theirs, reading, floor=None):
        best, = tool.largest_shares([tool.Sequence(ours, None)], [tool.Sequence(theirs, None)], reading, reading.limit if floor is None else floor)
        return best

    def test_the_limits(self):
        """32 of the 53 fingerprints of a stretch of steps, 52 of the 65 of a stretch of text."""
        for reading, size, needed in ((STEPS, 53, 32), (TEXT, 65, 52)):
            tokens = needed + reading.run - 1
            same = self.sequence(0, tokens)
            ours = same + self.sequence(1000, 100)
            best = self.share(ours, self.sequence(2000, 100) + same + self.sequence(3000, 100), reading)
            self.assertEqual(best[0], needed / size)
            self.assertIsNone(self.share(ours, self.sequence(2000, 100) + same[:-1] + self.sequence(3000, 100), reading))

    def test_a_stretch_is_found_wherever_it_lies(self):
        for reading in tool.READINGS:
            same = self.sequence(0, reading.stretch)
            for before in range(0, 2 * reading.stretch + 2, 7):
                for other in range(0, 2 * reading.stretch + 2, 11):
                    best = self.share(self.sequence(1000, before) + same + self.sequence(2000, 5), self.sequence(3000, other) + same, reading)
                    self.assertEqual(best, (1.0, 0, before, other))

    def test_a_repeated_fingerprint_counts_once(self):
        table = "xk" * 200
        self.assertEqual(tool.largest_shares([tool.Sequence(table, None)], [tool.Sequence(table, None)], STEPS, 0.01)[0][0], 2 / 53)

    def test_what_the_files_share_far_apart_is_not_added(self):
        first, second = self.sequence(0, 30), self.sequence(100, 30)
        theirs = first + self.sequence(2000, 200) + second
        self.assertEqual(self.share(first + second, theirs, STEPS, 0.2)[0], 23 / 53)

    def test_work_counts_postings_and_fingerprints(self):
        short = tool.Sequence(self.sequence(0, 39), None)
        work = Counter()
        self.assertEqual(tool.largest_shares([short], [short], STEPS, STEPS.limit, work),
                         [(32 / 53, 0, 0, 0)])
        self.assertEqual(work, {"fingerprints built": 96, "index entries": 32, "span postings": 32,
                                "candidate pairs": 1, "window fingerprints": 64})

    def test_files_shorter_than_a_stretch(self):
        for text in ("", "x", self.sequence(0, STEPS.run - 1)):
            self.assertIsNone(self.share(text, self.sequence(0, 300), STEPS))
            self.assertIsNone(self.share(self.sequence(0, 300), text, STEPS))
        short = self.sequence(0, 39)
        self.assertEqual(self.share(short, short, STEPS), (32 / 53, 0, 0, 0))


class PlainComparisonTest(unittest.TestCase):
    """The shares of the judge against those of comparing all stretches of all files."""

    @staticmethod
    def marks(tokens, reading):
        return [tokens[i:i + reading.run] for i in range(len(tokens) - reading.run + 1)]

    def plain(self, ours, theirs, reading):
        """The most distinct fingerprints a stretch of `ours` and one of any of `theirs` have in common."""
        size = reading.stretch - reading.run + 1

        def stretches(tokens):
            marks = self.marks(tokens, reading)
            return [set(marks[i:i + size]) for i in range(max(1, len(marks) - size + 1))]

        others = [stretch for tokens in theirs for stretch in stretches(tokens)]
        return max(len(own & other) for own in stretches(ours) for other in others)

    def test_the_shares_of_random_inputs(self):
        chosen = random.Random(333)
        found, unfound = 0, 0
        for case in range(60):
            reading = tool.Reading("t", chosen.randint(2, 3), chosen.randint(8, 20), 0.5)
            size = reading.stretch - reading.run + 1
            alphabet = "abcdefghij"[:chosen.randint(3, 10)]

            def word(longest):
                return "".join(chosen.choice(alphabet) for _ in range(chosen.randint(0, longest)))

            theirs = [word(120) for _ in range(chosen.randint(1, 3))]
            ours = []
            for _ in range(3):
                other = chosen.choice(theirs)
                start = chosen.randrange(len(other) + 1)
                ours.append(word(50) + other[start:start + chosen.randint(0, 30)] + word(50))
            for floor in (0.2, 0.5, 0.8):
                with self.subTest(case=case, floor=floor):
                    got = tool.largest_shares([tool.Sequence(text, None) for text in ours],
                                              [tool.Sequence(text, None) for text in theirs], reading, floor)
                    for text, best in zip(ours, got):
                        common = self.plain(text, theirs, reading)
                        if common / size < floor - 1e-9:
                            unfound += 1
                            self.assertIsNone(best)
                            continue
                        found += 1
                        share, other, start, other_start = best
                        self.assertEqual(share, common / size)
                        shared = set(self.marks(text, reading)[start:start + size]) & set(self.marks(theirs[other], reading)[other_start:other_start + size])
                        self.assertEqual(len(shared), common)
        self.assertGreater(found, 100)
        self.assertGreater(unfound, 100)


class ReadingTest(unittest.TestCase):
    def test_work_counts_matches_and_reader_visits(self):
        text = "for i in xs { f(i) } // end"
        work = Counter()
        tokens = tool.lex(text, True, work)
        tool.read_steps(tokens, text, True, {}, work)
        tool.read_text(tokens, text, True, {}, work)
        self.assertEqual(work, {"lexer matches": 11, "lexer characters": 36,
                                "step token visits": 11, "text token visits": 40})

    def test_unclosed_delimiters_do_not_rescan_the_rest_of_the_file(self):
        # Every raw opener lacks its closing quote and hashes. The C comment
        # has no closer, so its inner openers must never start a new search.
        for delimiter, swift, text, token_count in (
                ("raw string", True, ('###" /* \n') * 512, 512 * 4),
                ("raw multiline string", True, ('###""" /* """\n') * 512, 512 * 4),
                ("block comment", False, ('/* " \n') * 512, 0)):
            with self.subTest(delimiter=delimiter):
                work = Counter()
                tokens = tool.lex(text, swift, work)
                self.assertIn(work["lexer characters"], range(1, 8 * len(text) + 1))
                self.assertEqual(len(tokens), token_count)

    def test_the_languages_have_their_steps_in_common(self):
        for c, swift, expected in (
                ("int total = a->count;", "let total: Int = a.count", "x=x"),
                ("n++;", "n += 1", "x+=x"),
                ("if (!p || n >= 3) return NULL;", "if p == nil || n >= 3 { return nil }", None),
                ("if (a > b) { return a; } else return b;", "if a > b { return a } else { return b }", "ixcxrxlrx"),
                ("if (n == 0) return; x = 1;", "guard n == 0 else { return }\nx = 1", "ixexrx=x"),
                ("for (size_t i = 0; i < n; i++) { s += v[i]; }", "for i in 0..<n { s += v[i] }", "wx+=x"),
                ("while (x & (1 << (y % 8)))", "while x & (1 << (y % 8))", "wx&xSx%x"),
                ("switch (c) { case 'a': return 1; default: return 2; }", "switch c { case \"a\": return 1\ndefault: return 2 }", "sxkxrxkrx"),
                ("Node *node = *list; *list = node->next; f(&node);", "var node = list\nlist = node.next\nf(&node)", "x=x=x"),
                ("[self add:a to:b];", "add(a, to: b)", "x"),
                ("return a ? b : -c;", "return a ? b : -c", "rxqx"),
                ("x = y &~ z;", "x = y & ~z", "x=x&~x"),
                ("std::map<int, id> m = x;", "let m: [Int: Any?] = x", "x=x")):
            with self.subTest(c=c):
                if expected is None:
                    self.assertEqual((steps(c, False), steps(swift, True)), ("ixbxcxrx", "ixexbxcxrx"))
                else:
                    self.assertEqual((steps(c, False), steps(swift, True)), (expected, expected))

    def test_a_label_is_no_keyword(self):
        self.assertEqual(steps("func entry(for key: K) -> V { if a < b { return c } }", True), "xixcxrx")
        self.assertEqual(steps("f(a, default: 1, in: .default)", True), "x")

    def test_what_is_no_code_is_not_read(self):
        self.assertEqual(steps("#if os(Linux)\n// a = b\n/* c = d\n e = f */ g = h\n#endif\n", True), "x=x")
        self.assertEqual(steps("#include <a.h>\n#define LOW(x) \\\n  ((x) % 8)\n// a = b\n@import Foundation;", False), "x%x")
        self.assertEqual(steps("a = \"if b == c // \\\" d\" + #\"\\\"#\n+ \"\"\"\n x = y \" z\n\"\"\"\nreturn", True), "x=x+x+xr")
        self.assertEqual(steps("a = @\"if b\" + 'c' + \"\\\\\";\nreturn 1'000;", False), "x=x+x+xrx")

    def test_what_does_not_end_is_read_to_its_end(self):
        self.assertEqual(steps("a = \"b = c\nd = e", True), "x=x=x")
        self.assertEqual(steps("a = 'b = c\nd = e", False), "x=x=x")
        self.assertEqual(steps("a = b /* c = d", False), "x=x")
        self.assertEqual(steps("for (a; b", False), "w")
        self.assertEqual(steps("for a in b", True), "w")


# ADR-0247: the original work limits were set for the tree at d62cf3480f.
REFERENCE_CHARACTERS = 27_467_979
REFERENCE_LIMITS = {
    "lexer characters": 8 * REFERENCE_CHARACTERS,
    "lexer matches": 5_200_000,
    "step token visits": 5_100_000,
    "text token visits": 20_000_000,
    "fingerprints built": 5_500_000,
    "index entries": 450_000,
}
# ADR-0333: these follow the files compared, so they are bounded per character of Sources/, in
# proportion to the characters of ThirdParty/. Set for the trees of 3a558b2626, where the judge
# counts 7,625,929 span postings, 8,401 window fingerprints and 150 candidate pairs; before it
# counted 92,770,137, 447,202 and 150 there, under limits of 98,052,665, 490,263 and 245.
SOURCES_CHARACTERS = 9_892_849
THIRDPARTY_CHARACTERS = 57_439_865
SOURCES_LIMITS = {
    "span postings": 13_700_000,
    "window fingerprints": 15_000,
    "candidate pairs": 230,
}


def expected_input(root):
    """Inventory the two trees independently of the judge's file selection."""
    paths = subprocess.run(["git", "-C", root, "ls-files", "-z", "--cached",
                            "--others", "--exclude-standard", "--", "Sources/", "ThirdParty/"],
                           check=True, stdout=subprocess.PIPE).stdout
    sizes = {}
    for path in set(os.fsdecode(paths).split("\0")) - {""}:
        full = os.path.join(root, path)
        if not os.path.lexists(full):
            continue  # A deleted tracked file is no longer input.
        if not os.path.isfile(full):
            raise ValueError(f"{path} is not a file")
        with open(full, encoding="utf-8", errors="replace") as file:
            sizes[path] = len(file.read())
    return sizes


class BudgetAssertions:
    def assert_input_read_once(self, sizes, reads, work):
        self.assertEqual(reads, Counter(sizes.keys()))
        self.assertEqual(work["source characters"], sum(sizes.values()))

    def assert_relative_budget(self, work):
        characters, ours = work["source characters"], work["Sources characters"]
        # Integer arithmetic preserves the exact ratio, including for small counters.
        limits = {unit: limit * characters // REFERENCE_CHARACTERS for unit, limit in REFERENCE_LIMITS.items()}
        for unit, limit in SOURCES_LIMITS.items():
            limits[unit] = limit * ours * (characters - ours) // (SOURCES_CHARACTERS * THIRDPARTY_CHARACTERS)
        for unit, limit in limits.items():
            self.assertGreaterEqual(work[unit], 1, unit)
            self.assertLessEqual(work[unit], limit, unit)


class InventoryTest(Repository):
    def test_inventory_counts_tracked_and_untracked_files_in_both_trees(self):
        self.branch()
        removed = "ThirdParty/intervals/interval-list.mm"
        os.remove(os.path.join(self.root, removed))
        self.put("ThirdParty/.Hidden", "é\n")
        self.put("ThirdParty/.hidden", "")
        self.put("Sources/data.swift/child", "x")
        os.symlink("../ThirdParty/.Hidden", os.path.join(self.root, "Sources/Link"))
        with open(os.path.join(self.root, "ThirdParty/bytes"), "wb") as file:
            file.write(b"\xff\r\n")
        self.assertEqual(expected_input(self.root), {
            "Sources/Own/Kept.swift": len(fixture("OwnWay.swift")),
            "Sources/data.swift/child": 1,
            "Sources/Link": 2,
            "ThirdParty/wrap/Sources/LineWrapper.swift": len(fixture("LineWrapper.swift")),
            "ThirdParty/.Hidden": 2,
            "ThirdParty/.hidden": 0,
            "ThirdParty/bytes": 2,
        })

    def test_inventory_rejects_non_files(self):
        self.branch()
        path = os.path.join(self.root, "ThirdParty/intervals/interval-list.mm")
        os.remove(path)
        for create in (os.mkfifo, lambda path: os.symlink("missing", path)):
            with self.subTest(create=create):
                create(path)
                try:
                    with self.assertRaisesRegex(ValueError, "interval-list.mm is not a file"):
                        expected_input(self.root)
                finally:
                    os.remove(path)


class BudgetTest(BudgetAssertions, unittest.TestCase):
    def test_growing_the_vendored_input_preserves_the_budget(self):
        # Doubling the input and its work at the original limits must still pass,
        # even beyond the old 36-million-character source ceiling. With Sources/ as
        # it is, the counts of ADR-0333 may grow as ThirdParty/ does and no more.
        for scale in (1, 2):
            work = Counter({unit: limit * scale for unit, limit in REFERENCE_LIMITS.items()})
            work["source characters"] = REFERENCE_CHARACTERS * scale
            work["Sources characters"] = SOURCES_CHARACTERS
            vendored = REFERENCE_CHARACTERS * scale - SOURCES_CHARACTERS
            for unit, limit in SOURCES_LIMITS.items():
                work[unit] = limit * vendored // THIRDPARTY_CHARACTERS
            self.assert_relative_budget(work)

    def test_extra_work_per_character_or_token_exceeds_the_budget(self):
        ours, theirs = SOURCES_CHARACTERS * 2 + 1, THIRDPARTY_CHARACTERS * 3 + 1
        characters = ours + theirs
        work = Counter({unit: limit * characters // REFERENCE_CHARACTERS
                        for unit, limit in REFERENCE_LIMITS.items()})
        for unit, limit in SOURCES_LIMITS.items():
            work[unit] = limit * ours * theirs // (SOURCES_CHARACTERS * THIRDPARTY_CHARACTERS)
        work["source characters"], work["Sources characters"] = characters, ours
        self.assert_relative_budget(work)
        for unit in [*REFERENCE_LIMITS, *SOURCES_LIMITS]:
            with self.subTest(unit=unit):
                excessive = work.copy()
                excessive[unit] += 1
                with self.assertRaisesRegex(AssertionError, re.escape(unit)):
                    self.assert_relative_budget(excessive)

    def test_reading_a_file_twice_or_omitting_one_fails_even_with_equal_characters(self):
        sizes = {"Sources/a.swift": 12, "ThirdParty/b.txt": 12, "ThirdParty/empty": 0}
        reads = Counter(sizes.keys())
        work = Counter({"source characters": 24})
        self.assert_input_read_once(sizes, reads, work)
        for incorrect in (reads + Counter({"Sources/a.swift": 1}),
                          reads + Counter({"ThirdParty/empty": 1}),
                          reads - Counter({"ThirdParty/empty": 1}),
                          reads + Counter({"Sources/a.swift": 1}) - Counter({"ThirdParty/b.txt": 1})):
            with self.subTest(reads=incorrect), self.assertRaises(AssertionError):
                self.assert_input_read_once(sizes, incorrect, work)
        with self.assertRaises(AssertionError):
            self.assert_input_read_once(sizes, reads, Counter({"source characters": 25}))


class GrowthTest(unittest.TestCase):
    """The counts of ADR-0333 on a small input, and when either tree is doubled."""

    # At most twice the 16, 688 and 2,236 the judge counts on the input that is not doubled.
    LIMITS = {"candidate pairs": 30, "span postings": 1_300, "window fingerprints": 4_000}
    MARGIN = 0.1

    def assert_bounded(self, judge):
        """`judge(ours, theirs, work)` on files that each copy one passage of one vendored file,
        have their own text around it and, among themselves, one passage in common."""
        used = [0x4E00]

        def fresh(count):
            used[0] += count
            return "".join(map(chr, range(used[0] - count, used[0])))

        common = fresh(120)
        theirs = [fresh(400) for _ in range(4)]
        ours = [fresh(60) + theirs[i % 4][100:150] + fresh(60) + common + fresh(60) for i in range(8)]
        counts = []
        for own, other in ((ours[:4], theirs), (ours, theirs), (ours[:4], theirs * 2)):
            work = Counter()
            judge([tool.Sequence(text, None) for text in own], [tool.Sequence(text, None) for text in other], work)
            counts.append(work)
        for unit, limit in self.LIMITS.items():
            self.assertGreaterEqual(counts[0][unit], 1, unit)
            self.assertLessEqual(counts[0][unit], limit, unit)
            for doubled, work in zip(("Sources/", "ThirdParty/"), counts[1:]):
                self.assertLessEqual(work[unit], 2 * (1 + self.MARGIN) * counts[0][unit], "%s, %s doubled" % (unit, doubled))

    @staticmethod
    def judge(ours, theirs, work):
        return tool.largest_shares(ours, theirs, STEPS, STEPS.limit, work)

    def test_doubling_either_tree_at_most_doubles_the_counts(self):
        self.assert_bounded(self.judge)

    def test_a_judge_that_compares_our_files_with_each_other_fails(self):
        with self.assertRaisesRegex(AssertionError, "span postings|window fingerprints|candidate pairs"):
            self.assert_bounded(lambda ours, theirs, work: self.judge(ours, theirs + ours, work))

    def test_our_files_compared_with_each_other_grow_faster_than_their_tree(self):
        # The doubling alone tells that judge apart, whatever the limits.
        with patch.dict(self.LIMITS, {unit: 10 ** 9 for unit in self.LIMITS}):
            with self.assertRaisesRegex(AssertionError, "Sources/ doubled"):
                self.assert_bounded(lambda ours, theirs, work: self.judge(ours, theirs + ours, work))

    def test_a_judge_that_takes_every_pair_of_spans_fails(self):
        size = STEPS.stretch - STEPS.run + 1
        shared_by_spans = tool.shared_by_spans

        def every_pair(ours, theirs, work):
            spans = sum(max(1, len(sequence.tokens) // size + 1) for sequence in theirs)

            def every_span(marks, index, least, work=None):
                shared_by_spans(marks, index, least, work)
                return dict.fromkeys(range(spans), least + 1)

            with patch.object(tool, "shared_by_spans", every_span):
                return self.judge(ours, theirs, work)

        with self.assertRaisesRegex(AssertionError, "candidate pairs"):
            self.assert_bounded(every_pair)


class TreeTest(BudgetAssertions, unittest.TestCase):
    def test_every_file_of_sources_passes_within_work_budget(self):
        """Judge the full tree and bound the work independently of machine load."""
        sizes = expected_input(ROOT)
        work, reads = Counter(), Counter()
        content = tool.content

        def read(root, path):
            reads[path] += 1
            return content(root, path)

        stdout, stderr = StringIO(), StringIO()
        with patch.object(tool, "content", side_effect=read), redirect_stdout(stdout), redirect_stderr(stderr):
            status = tool.judge(ROOT, "all", work)
        output = stdout.getvalue()
        self.assertEqual((status, stderr.getvalue()), (0, ""), output)
        sources = sum(path.startswith("Sources/") for path in sizes)
        self.assertGreaterEqual(sources, 50)
        self.assertEqual(output, "thirdparty-similarity: ok (%d files of Sources/, %d of ThirdParty/)\n"
                         % (sources, len(sizes) - sources))
        self.assert_input_read_once(sizes, reads, work)
        work["Sources characters"] = sum(size for path, size in sizes.items() if path.startswith("Sources/"))
        self.assert_relative_budget(work)

    def test_make_check_always_runs_it(self):
        self.assertIn("tools/thirdparty-similarity", load(CHECK).LINT)


if __name__ == "__main__":
    unittest.main()
