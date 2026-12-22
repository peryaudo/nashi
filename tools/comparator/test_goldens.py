# SPDX-License-Identifier: Apache-2.0
"""Tests of `tools/conform --goldens` (tools/comparator/README.md, "Modes"): every probe outside the
quarantine lists has a golden of its source, by the judge's own rule; a holdout probe is never
named; nothing has to be built; and `make check` runs it whatever the change reaches."""
import importlib.machinery
import importlib.util
import os
import sys
import unittest
import unittest.mock

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import judge  # noqa: E402
from test_conform import HOLDOUT, PUBLIC, SECRET, Case  # noqa: E402
from test_entries import fifo, run  # noqa: E402

ABSENT = "there is no golden; it needs an oracle run"
STALE = "the golden was produced from a different version of the probe source; it needs an oracle run"


def last(lacking, total):
    return "conform: %d of %d probes outside the quarantine lists have no golden to be judged by\n" % (lacking, total)


def files_by_status(tree):
    """Every entry of the tree with its kind, size and time of change; nothing is opened."""
    found = {}
    for directory, directories, names in os.walk(tree.root):
        for name in directories + names:
            path = os.path.join(directory, name)
            status = os.lstat(path)
            found[path] = status.st_mode, status.st_size, status.st_mtime_ns
    return found


class Goldens(Case):
    """A tree of four probes in two modules, each with a golden and none with a Linux result."""

    def setUp(self):
        super().setUp()
        for probe_id, kind in (("M/A/p", PUBLIC), ("N/B/q", PUBLIC), ("M/A/" + SECRET, HOLDOUT), ("N/B/%s_2" % SECRET, HOLDOUT)):
            self.tree.probe(probe_id, kind, actual=None)

    def says(self, code, *lines):
        """The command ends with `code` and prints exactly these lines; it writes nothing."""
        before = files_by_status(self.tree)
        self.assertEqual(run(self.tree, "--goldens"), (code, "".join(lines)))
        self.assertEqual(files_by_status(self.tree), before)

    def lose(self, probe_id, kind=PUBLIC):
        os.remove(self.tree.golden_path(probe_id, kind))

    def change(self, probe_id, kind=PUBLIC):
        self.tree.write(self.tree.source(probe_id, kind), "// another version\n")


class Command(Goldens):
    def test_passes_when_every_probe_has_its_golden_though_none_was_built(self):
        self.says(0, last(0, 4))

    def test_a_public_probe_without_a_golden_is_named_in_whatever_area_it_is(self):
        self.lose("M/A/p")
        self.says(1, "NO_GOLDEN M/A/p: %s\n" % ABSENT, last(1, 4))
        self.lose("N/B/q")
        self.says(1, "NO_GOLDEN M/A/p: %s\n" % ABSENT, "NO_GOLDEN N/B/q: %s\n" % ABSENT, last(2, 4))

    def test_a_golden_of_another_version_of_the_source_is_none(self):
        self.change("M/A/p")
        self.says(1, "NO_GOLDEN M/A/p: %s\n" % STALE, last(1, 4))

    def test_the_holdout_is_given_by_area_and_count_only(self):
        self.lose("M/A/" + SECRET, HOLDOUT)
        self.says(1, "NO_GOLDEN M/A: 1 holdout probe\n", last(1, 4))
        self.tree.probe("M/A/%s_3" % SECRET, HOLDOUT, golden=None, actual=None)
        self.change("N/B/%s_2" % SECRET, HOLDOUT)
        self.says(1, "NO_GOLDEN M/A: 2 holdout probes\n", "NO_GOLDEN N/B: 1 holdout probe\n", last(3, 5))

    def test_either_quarantine_list_excuses_exactly_the_probes_it_holds(self):
        self.lose("M/A/p")
        self.change("M/A/" + SECRET, HOLDOUT)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILES[PUBLIC]), "M/A/p 3 runs disagreed\n")
        self.says(1, "NO_GOLDEN M/A: 1 holdout probe\n", last(1, 3))
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT]), "M/A/%s 3 runs disagreed\n" % SECRET)
        self.says(0, last(0, 2))
        self.lose("N/B/q")
        self.says(1, "NO_GOLDEN N/B/q: %s\n" % ABSENT, last(1, 2))

    def test_a_golden_that_cannot_be_used_does_not_pass(self):
        self.tree.write(self.tree.golden_path("M/A/p"), "[]")
        self.tree.write(self.tree.golden_path("M/A/" + SECRET, HOLDOUT), "{")
        self.says(1, "FAIL M/A/p: malformed golden: the document must be an object\n", "FAIL M/A: 1 holdout probe\n", last(2, 4))

    def test_an_entry_that_is_not_a_regular_file_is_no_golden_and_is_not_opened(self):
        self.lose("M/A/p")
        fifo(self.tree.golden_path("M/A/p"))
        self.says(1, "FAIL M/A/p: the golden cannot be read: it is a FIFO, not a regular file\n", last(1, 4))
        self.lose("M/A/p")
        os.symlink(self.tree.golden_path("N/B/q"), self.tree.golden_path("M/A/p"))
        self.says(1, "FAIL M/A/p: the golden cannot be read: it is a symbolic link, not a regular file\n", last(1, 4))
        self.lose("M/A/p")
        os.mkdir(self.tree.golden_path("M/A/p"))
        self.says(1, "FAIL M/A/p: the golden cannot be read: it is a directory, not a regular file\n", last(1, 4))

    def test_a_golden_under_another_spelling_does_not_stand_in(self):
        os.rename(self.tree.golden_path("M/A/p"), self.tree.golden_path("M/A/P"))
        code, out = run(self.tree, "--goldens")
        self.assertEqual(code, 1, out)
        self.assertIn("FAIL M/A/p: the golden cannot be read: another entry differs", out)
        os.rename(self.tree.golden_path("M/A/P"), self.tree.golden_path("M/A/p") + ".bak")
        self.says(1, "NO_GOLDEN M/A/p: %s\n" % ABSENT, last(1, 4))

    def test_it_lacks_a_golden_exactly_where_the_judge_answers_no_golden(self):
        self.lose("M/A/p")
        self.change("M/A/" + SECRET, HOLDOUT)
        # With Linux results for every probe, only the golden decides the other verdicts.
        for probe_id, kind in (("M/A/p", PUBLIC), ("N/B/q", PUBLIC), ("M/A/" + SECRET, HOLDOUT), ("N/B/%s_2" % SECRET, HOLDOUT)):
            self.tree.document(self.tree.result_path(probe_id, kind), probe_id, kind, records=[{"key": "v", "kind": "value", "value": 1}])
        judged = self.tree.results_by_id(holdout=True)
        self.assertEqual(sorted(judged.values()), ["NO_GOLDEN", "NO_GOLDEN", "PASS", "PASS"])
        total, lacking = judge.without_golden(self.tree.root)
        self.assertEqual(total, 4)
        self.assertEqual({entry[1]: entry[2] for entry in lacking}, {i: r for i, r in judged.items() if r == "NO_GOLDEN"})

    def test_a_tree_that_cannot_be_judged_stops_it(self):
        def refused(expect):
            code, out = run(self.tree, "--goldens")
            self.assertEqual(code, 2, out)
            self.assertIn(expect, out)
            self.assertNotIn(SECRET, out)
            self.assertNotIn("probes outside", out)

        quarantine = self.tree.path(*judge.QUARANTINE_FILES[PUBLIC])
        for text, expect in (("nonsense\n", "is not a probe id"), ("M/A/p\nM/A/p\n", "is listed twice")):
            self.tree.write(quarantine, text)
            refused(expect)
        os.remove(quarantine)
        self.tree.probe("M/A/p", HOLDOUT)
        refused("exist in both the public set and the holdout")
        os.remove(self.tree.source("M/A/p", HOLDOUT))
        fifo(self.tree.source("M/A/%s_fifo" % SECRET, HOLDOUT))
        refused("is not a regular file")
        os.remove(self.tree.source("M/A/%s_fifo" % SECRET, HOLDOUT))
        self.says(0, last(0, 4))
        os.rename(self.tree.path("conformance", "holdout"), self.tree.path("elsewhere"))
        refused("conformance/holdout is missing")

    def test_it_takes_no_option_but_the_tree(self):
        for extra in (("--filter", "M/A"), ("--holdout",), ("--ratchet",), ("--move-quarantine",), ("--no-write",), ("--json",), ("--timeout", "3")):  # limit: rejected input, nothing runs
            code, out = run(self.tree, "--goldens", *extra)
            self.assertEqual(code, 2, (extra, out))
            self.assertIn("it takes --root, not %s" % extra[0], out)


class AFileThatGrows(Case):
    """`contents` asks for the size it was told first; what was written since is read too, up to the limit."""

    def test_what_was_written_after_the_size_was_taken_is_read_and_held_to_the_limit(self):
        path = self.tree.path("file")
        self.tree.write(path, "x" * 100)
        real = os.fstat

        def earlier(handle):
            fields = list(real(handle))
            fields[6] = 10
            return os.stat_result(fields)

        with unittest.mock.patch.object(judge.os, "fstat", earlier):
            self.assertEqual(judge.contents(path)[0], b"x" * 100)
            with unittest.mock.patch.object(judge, "MAX_FILE_BYTES", 100):
                self.assertEqual(judge.contents(path)[0], b"x" * 100)
            with unittest.mock.patch.object(judge, "MAX_FILE_BYTES", 99), self.assertRaisesRegex(ValueError, "larger than 99 bytes"):
                judge.contents(path)


class MakeCheck(unittest.TestCase):
    def test_it_is_a_lint_of_every_run(self):
        loader = importlib.machinery.SourceFileLoader("check_for_goldens", os.path.join(os.path.dirname(HERE), "check"))
        check = importlib.util.module_from_spec(importlib.util.spec_from_loader("check_for_goldens", loader))
        loader.exec_module(check)
        self.assertEqual(check.LINT.count("tools/conform --goldens"), 1)


if __name__ == "__main__":
    unittest.main()
