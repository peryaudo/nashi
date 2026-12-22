# SPDX-License-Identifier: Apache-2.0
"""Tests of the one reading (README.md, "One reading"): a process reads a file or a directory
that stays as it is once, reads again whatever has changed, and the verification of the judges
runs tools/conform in children forked from the process that has read the tree. What is printed
for a tree is the same as with every file read every time and every command started anew."""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
import shutil
import signal
import subprocess
import sys
import time
import unittest
import unittest.mock

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "harness"))
from hang_limit import HANG_LIMIT

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import judge  # noqa: E402
from test_conform import CONFORM, HOLDOUT, PUBLIC, SECRET, Case, records  # noqa: E402

SETTLED = 10 * 1000 ** 3


def later():
    """A clock by which every file written so far was written long ago."""
    return time.time_ns() + SETTLED


def unsettled(root):
    """The clock as it is, held short of two seconds (README.md, "One reading") after the oldest
    entry below `root` changed: however slowly a test runs, nothing there is old enough to be kept."""
    paths = [root] + [os.path.join(top, name) for top, directories, files in os.walk(root) for name in directories + files]
    oldest = min(max(status.st_mtime_ns, status.st_ctime_ns) for status in map(os.lstat, paths))
    return lambda: min(time.time_ns(), oldest + 2 * 10 ** 9 - 1)


def load():
    loader = importlib.machinery.SourceFileLoader("conform_for_reading", CONFORM)
    command = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_for_reading", loader))
    loader.exec_module(command)
    return command


def tick():
    """Waits until the file system's clock has moved on. Under the clock `later` a file is kept
    however lately it was written, so a test that changes it again must do so in a later tick,
    as every change is that comes SETTLED_NS after the last one."""
    time.sleep(0.05)


def rewrite(path, text, keep_times=True):
    """Other bytes of the same length in the same file, with the times a writer can set left as they were."""
    if keep_times:
        tick()
    before = os.stat(path)
    with open(path, "r+") as f:
        assert len(f.read()) == len(text), "the test changes a file without changing its size"
        f.seek(0)
        f.write(text)
    if keep_times:
        os.utime(path, ns=(before.st_atime_ns, before.st_mtime_ns))
    after = os.stat(path)
    assert (after.st_ino, after.st_size, after.st_mtime_ns) == (before.st_ino, before.st_size, before.st_mtime_ns) or not keep_times


class Reads:
    """Counts what is read while it is entered: the files opened for their content and the directories listed."""

    def __init__(self):
        self.files, self.directories = [], []

    def __enter__(self):
        real_contents, real_listdir = judge.contents, os.listdir

        def contents(path):
            self.files.append(path)
            return real_contents(path)

        def listdir(handle):
            if type(handle) is int:  # a directory on the way to a document; the layout's own are listed by name
                self.directories.append(handle)
            return real_listdir(handle)

        self.patches = [unittest.mock.patch.object(judge, "contents", contents), unittest.mock.patch.object(judge.os, "listdir", listdir)]
        for patch in self.patches:
            patch.start()
        return self

    def __exit__(self, *exc):
        for patch in self.patches:
            patch.stop()

    def documents(self):
        """The reads of probe sources, goldens, and results (not those of the lists and of STATUS.json)."""
        return [path for path in self.files if path.endswith(".swift") or (path.endswith(".json") and not path.endswith("STATUS.json"))]


class ReadingCase(Case):
    def setUp(self):
        super().setUp()
        real = judge.KEPT
        self.addCleanup(setattr, judge, "KEPT", real)
        judge.KEPT = judge.Reading(clock=later)

    def healthy(self):
        self.tree.probe("M/A/passes")
        self.tree.probe("M/A/differs", actual=2)
        self.tree.probe("M/B/traps", status="trap")
        self.tree.probe("M/A/" + SECRET, kind=HOLDOUT)
        self.tree.probe("M/B/" + SECRET, kind=HOLDOUT, actual=3)
        return self.tree

    def verdicts(self):
        report = judge.run(self.tree.root, holdout=True, write=False)
        return {(entry["set"], entry["id"]): (entry["result"], entry["details"]) for entry in report.entries}


class OneReading(ReadingCase):
    def test_a_tree_that_stays_as_it_is_is_read_once(self):
        self.healthy()
        with Reads() as first:
            before = self.verdicts()
        # Five probes: a source, a golden, and a result each, and no file twice.
        self.assertEqual(len(first.documents()), 15)
        self.assertEqual(len(set(first.documents())), 15)
        # Each directory on the way to a golden or a result is listed once, however many documents lie in it.
        self.assertEqual(len(first.directories), len({key for key in judge.KEPT.entries if key[0] == "names"}))
        self.assertGreater(len(first.directories), 0)
        with Reads() as second:
            after = self.verdicts()
        self.assertEqual(after, before)
        self.assertEqual((second.documents(), second.directories), ([], []))
        self.assertEqual(sorted(result for result, _ in after.values()), ["FAIL", "FAIL", "PASS", "PASS", "TRAP"])

    def test_a_directory_is_listed_once_for_all_the_documents_in_it(self):
        for index in range(40):
            self.tree.probe("M/A/p%d" % index)
        with Reads() as reads:
            self.verdicts()
        # goldens, goldens/M, goldens/M/A, results, results/M, results/M/A
        self.assertEqual(len(reads.directories), 6)

    def test_with_nothing_kept_every_run_reads_everything(self):
        self.healthy()
        judge.KEPT.enabled = False
        for _ in range(2):
            with Reads() as reads:
                self.verdicts()
            self.assertEqual(len(reads.documents()), 15)
            self.assertGreater(len(reads.directories), 15)
        self.assertEqual(judge.KEPT.entries, {})

    def test_a_golden_that_changed_is_read_again(self):
        self.healthy()
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "PASS")
        path = self.tree.golden_path("M/A/passes")
        with open(path) as f:
            text = f.read()
        rewrite(path, text.replace('"value": 1', '"value": 7'))
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")], ("FAIL", ['records[0] "v".value: expected 7, got 1']))
        rewrite(path, text)
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "PASS")

    def test_a_result_that_changed_is_read_again(self):
        self.healthy()
        self.assertEqual(self.verdicts()[(HOLDOUT, "M/A/" + SECRET)][0], "PASS")
        path = self.tree.result_path("M/A/" + SECRET, HOLDOUT)
        with open(path) as f:
            text = f.read()
        rewrite(path, text.replace('"value": 1', '"value": 7'))
        self.assertEqual(self.verdicts()[(HOLDOUT, "M/A/" + SECRET)][0], "FAIL")

    def test_a_source_that_changed_is_read_again(self):
        self.healthy()
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "PASS")
        rewrite(self.tree.source("M/A/passes"), "// PROBE M/A/passes\n")
        result, details = self.verdicts()[(PUBLIC, "M/A/passes")]
        self.assertEqual(result, "NO_GOLDEN")
        self.assertIn("different version of the probe source", details[0])

    def test_a_file_that_was_replaced_is_read_again(self):
        """Another file under the name, of the same size and the same modification time."""
        self.healthy()
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "PASS")
        path = self.tree.result_path("M/A/passes")
        before = os.stat(path)
        with open(path) as f:
            text = f.read()
        tick()
        with open(path + ".new", "w") as f:
            f.write(text.replace('"value": 1', '"value": 7'))
        os.utime(path + ".new", ns=(before.st_atime_ns, before.st_mtime_ns))
        os.replace(path + ".new", path)
        self.assertEqual((os.stat(path).st_size, os.stat(path).st_mtime_ns), (before.st_size, before.st_mtime_ns))
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "FAIL")

    def test_a_file_that_is_gone_is_gone(self):
        self.healthy()
        self.verdicts()
        tick()
        os.remove(self.tree.result_path("M/A/passes"))
        os.remove(self.tree.golden_path("M/B/traps"))
        os.remove(self.tree.source("M/A/differs"))
        after = self.verdicts()
        self.assertEqual(after[(PUBLIC, "M/A/passes")], ("FAIL", ["there is no Linux result for this probe"]))
        self.assertEqual(after[(PUBLIC, "M/B/traps")], ("NO_GOLDEN", []))
        self.assertNotIn((PUBLIC, "M/A/differs"), after)

    def test_a_file_changed_right_after_it_was_read_is_not_taken_for_the_one_read(self):
        """With the clock as it is (`unsettled`): a file just written may change again within the
        same tick of the file system's clock, which leaves size, inode, and times as they were,
        so it is not kept."""
        self.tree.probe("M/A/passes")
        judge.KEPT = judge.Reading(clock=unsettled(self.tree.root))
        path = self.tree.result_path("M/A/passes")
        with open(path) as f:
            text = f.read()
        for index in range(300):
            value = 1 + index % 2
            rewrite(path, text.replace('"value": 1', '"value": %d' % value), keep_times=False)
            self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "PASS" if value == 1 else "FAIL", index)
        self.assertEqual(judge.KEPT.entries, {})
        self.assertEqual(judge.KEPT.taken, 0)

    def test_what_is_kept_is_what_was_settled_when_it_was_read(self):
        self.tree.probe("M/A/passes")
        now = time.time_ns()
        for ahead, kept in ((0, False), (judge.SETTLED_NS - 10 ** 9, False), (judge.SETTLED_NS + 10 ** 9, True)):
            judge.KEPT = judge.Reading(clock=lambda: now + ahead)
            self.verdicts()
            self.assertEqual(bool(judge.KEPT.entries), kept, ahead)
        # A file dated after the reading is not settled either.
        future = (now + 3600 * 10 ** 9, now + 3600 * 10 ** 9)
        os.utime(self.tree.golden_path("M/A/passes"), ns=future)
        judge.KEPT = judge.Reading(clock=later)
        self.verdicts()
        self.assertNotIn(("file", self.tree.golden_path("M/A/passes")), judge.KEPT.entries)
        self.assertIn(("file", self.tree.result_path("M/A/passes")), judge.KEPT.entries)

    def test_another_spelling_that_appears_is_seen(self):
        self.healthy()
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "PASS")
        twin = os.path.join(os.path.dirname(self.tree.golden_path("M/A/passes")), "PASSES.json")
        tick()
        shutil.copy(self.tree.golden_path("M/A/passes"), twin)
        result, details = self.verdicts()[(PUBLIC, "M/A/passes")]
        self.assertEqual(result, "FAIL")
        self.assertEqual(details, ["the golden cannot be read: another entry differs from a name on its path only in letter case (PASSES.json for passes.json)"])
        tick()
        os.remove(twin)
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "PASS")
        tick()
        os.mkdir(os.path.join(self.tree.results, "m"))
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")],
                         ("FAIL", ["the Linux result cannot be read: another entry differs from a name on its path only in letter case (m for M)"]))

    def test_a_symbolic_link_that_takes_the_place_of_a_directory_is_not_followed(self):
        self.healthy()
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "PASS")
        area = os.path.dirname(self.tree.result_path("M/A/passes"))
        tick()
        os.rename(area, area + "_moved")
        os.symlink(area + "_moved", area)
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")],
                         ("FAIL", ["the Linux result cannot be read: a directory on the way to it is a symbolic link"]))
        self.assertEqual(self.verdicts()[(PUBLIC, "M/B/traps")][0], "TRAP")

    def test_a_fifo_that_takes_the_place_of_a_document_is_not_opened(self):
        self.healthy()
        self.verdicts()
        path = self.tree.result_path("M/A/passes")
        tick()
        os.remove(path)
        os.mkfifo(path)
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")], ("FAIL", ["the Linux result cannot be read: it is a FIFO, not a regular file"]))

    def test_a_document_that_cannot_be_used_stays_unusable_and_usable_again_once_it_is_written(self):
        self.healthy()
        path = self.tree.result_path("M/A/passes")
        with open(path) as f:
            text = f.read()
        self.tree.write(path, "{")
        first = self.verdicts()[(PUBLIC, "M/A/passes")]
        self.assertEqual(first[0], "FAIL")
        self.assertIn("the Linux result cannot be read", first[1][0])
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")], first)
        tick()
        self.tree.write(path, text)
        self.assertEqual(self.verdicts()[(PUBLIC, "M/A/passes")][0], "PASS")

    def test_no_more_is_kept_than_the_bound(self):
        self.healthy()
        with unittest.mock.patch.object(judge, "KEPT_BYTES", 300):
            before = self.verdicts()
            self.assertLessEqual(judge.KEPT.held, 300)
            self.assertGreater(len(judge.KEPT.entries), 0)
            kept = len(judge.KEPT.entries)
            with Reads() as reads:
                self.assertEqual(self.verdicts(), before)
            self.assertGreater(len(reads.documents()), 0)
            self.assertLess(len(reads.documents()), 15)
            self.assertLessEqual(judge.KEPT.held, 300)
            self.assertEqual(len(judge.KEPT.entries), kept)
        self.assertEqual(judge.KEPT.held, sum(entry[2] for entry in judge.KEPT.entries.values()))

    def test_what_was_read_from_an_entry_that_changed_makes_room(self):
        path = self.tree.path("file")
        self.tree.write(path, "abc")
        reading = judge.Reading(clock=later)
        reading.keep("key", os.stat(path), later(), b"abc", 3)
        self.assertEqual((reading.take("key", os.stat(path)), reading.held, reading.taken), ((True, b"abc"), 3, 1))
        self.assertEqual(reading.take("other", os.stat(path)), (False, None))
        rewrite(path, "abd")
        self.assertEqual((reading.take("key", os.stat(path)), reading.held, reading.entries, reading.taken), ((False, None), 0, {}, 1))
        # Kept again under the same key, the bytes held are those of the last reading alone.
        reading.keep("key", os.stat(path), later(), b"abd", 3)
        reading.keep("key", os.stat(path), later(), b"abd!", 4)
        self.assertEqual((reading.held, len(reading.entries)), (4, 1))

    def test_the_lists_are_read_again_when_a_run_has_written_them(self):
        """A plain run adds what passes to the list it read, and the next run reads the list as written."""
        self.healthy()
        self.tree.listing(PUBLIC, ["M/A/differs"])
        judge.run(self.tree.root, holdout=True)
        self.assertEqual(self.tree.listed(), ["M/A/differs", "M/A/passes"])
        self.assertEqual(judge.run(self.tree.root, mode="ratchet").listed, 3)
        tick()
        self.tree.probe("M/A/new")
        judge.run(self.tree.root, holdout=True)
        self.assertEqual(self.tree.listed(), ["M/A/differs", "M/A/new", "M/A/passes"])
        report = judge.run(self.tree.root, mode="ratchet")
        self.assertEqual((report.listed, [violation["id"] for violation in report.ratchet]), (4, ["M/A/differs"]))
        tick()
        self.tree.quarantine("M/A/differs")
        self.assertEqual(judge.run(self.tree.root, mode="ratchet").ratchet, [])


# ---- the lines printed ----

def rich(tree):
    """A tree with every result, in both sets, with lists of passing probes that are violated."""
    tree.probe("M/A/passes")
    tree.probe("M/A/passes_too")
    tree.probe("M/A/differs", actual=2)
    tree.probe("M/A/listed_and_differs", actual=5)
    tree.probe("M/B/traps", status="trap")
    tree.probe("M/B/listed_and_traps", status="trap")
    tree.probe("M/B/no_golden", golden=None)
    tree.probe("M/B/no_result", actual=None)
    tree.probe("M/B/crashed", status="crash", detail="the host ended on signal 4")
    tree.probe("M/B/quarantined", actual=9)
    tree.probe("M/C/stale")
    tree.write(tree.source("M/C/stale"), "// rewritten since the oracle ran it\n")
    tree.probe("M/C/malformed")
    tree.write(tree.golden_path("M/C/malformed"), "{")
    tree.probe("M/C/twin")
    shutil.copy(tree.golden_path("M/C/twin"), os.path.join(os.path.dirname(tree.golden_path("M/C/twin")), "TWIN.json"))
    tree.probe("N/A/passes")
    tree.probe("M/A/" + SECRET, kind=HOLDOUT)
    tree.probe("M/A/" + SECRET + "_fails", kind=HOLDOUT, actual=2)
    tree.probe("M/B/" + SECRET, kind=HOLDOUT, actual=4)
    tree.probe("N/A/" + SECRET, kind=HOLDOUT)
    tree.quarantine("M/B/quarantined")
    tree.listing(PUBLIC, ["M/A/passes", "M/A/listed_and_differs", "M/B/listed_and_traps", "M/A/gone", "N/A/passes"])
    tree.listing(HOLDOUT, ["M/A/" + SECRET, "M/B/" + SECRET, "N/A/" + SECRET])


def provable(tree):
    """A tree on which every line of the verification of the judges holds but (a), which names what waits for the oracle."""
    values = [{"key": "count", "kind": "value", "value": 3}, {"key": "flag", "kind": "value", "value": True}, {"key": "name", "kind": "value", "value": "abc"},
              {"key": "ratio", "kind": "value", "value": 1.5}, {"key": "items", "kind": "value", "value": [1, 2, 3]}]
    for probe_id, kind in (("M/A/rich", PUBLIC), ("M/A/plain", PUBLIC), ("M/B/" + SECRET, HOLDOUT), ("M/A/" + SECRET, HOLDOUT)):
        tree.probe(probe_id, kind=kind)
        for path in (tree.golden_path(probe_id, kind), tree.result_path(probe_id, kind)):
            tree.edit(path, records=values)
    tree.probe("M/A/differs", actual=2)
    tree.probe("M/B/waits", golden=None)


MODES = (
    (), ("--holdout",), ("--verbose", "--holdout"), ("--json", "--holdout"), ("--filter", "M/A", "--holdout"), ("--filter", "M/B/traps"), ("--filter", "N"),
    ("--filter", "X/Y"), ("--ratchet",), ("--ratchet", "--json"), ("--gate", "--holdout", "--filter", "M/A"), ("--gate", "--holdout", "--filter", "N/A"),
    ("--gate", "--holdout", "--filter", "N/A", "--json"), ("--modules", "N", "--holdout"), ("--verify-judges",), ("--verify-judges", "--json"),
)


class SameLines(ReadingCase):
    """What is printed for one tree, and the exit code, with every file read every time and
    every command of the verification started anew (as the comparator did before it kept what
    it read), and with one reading that the forked commands start from."""

    def run_command(self, command, arguments):
        """(exit code, standard output, standard error, the tools/conform processes started)."""
        started = []
        real = subprocess.run

        def counting(argv, **options):
            if CONFORM in argv:
                started.append(argv)
            return real(argv, **options)

        out, errors = io.StringIO(), io.StringIO()
        with unittest.mock.patch.object(subprocess, "run", counting), contextlib.redirect_stdout(out), contextlib.redirect_stderr(errors):
            status = command.main(["--root", self.tree.root, "--no-write"] + list(arguments) if "--verify-judges" not in arguments
                                  else ["--root", self.tree.root, "--results", self.tree.results] + list(arguments))
        return status, out.getvalue(), errors.getvalue(), len(started)

    def both_ways(self, arguments):
        command = load()
        judge.KEPT = judge.Reading(clock=later)
        judge.KEPT.enabled = False
        with unittest.mock.patch.object(command, "forking", contextlib.nullcontext):
            before = self.run_command(command, arguments)
        self.assertEqual((judge.KEPT.taken, judge.KEPT.entries), (0, {}))
        judge.KEPT = judge.Reading(clock=later)
        after = self.run_command(command, arguments)
        again = self.run_command(command, arguments)
        self.assertEqual(after[:3], before[:3], arguments)
        self.assertEqual(again[:3], before[:3], arguments)
        self.assertEqual((after[3], again[3]), (0, 0), arguments)
        self.assertGreater(judge.KEPT.taken, 0, arguments)
        self.assertNotIn("Traceback", before[2])
        self.assertNotIn(SECRET, before[1] + before[2])
        return before

    def test_every_mode_prints_the_same_for_a_tree_with_every_result(self):
        rich(self.tree)
        statuses = {}
        for arguments in MODES:
            with self.subTest(arguments=arguments):
                status, out, errors, started = self.both_ways(arguments)
                statuses[arguments] = status
                # Before, the verification started the command for every break it could make on this tree.
                self.assertEqual(started > 0, "--verify-judges" in arguments)
                self.assertTrue(out or errors)
        # The tree is one that the modes tell apart: the lines are not the same for want of anything to say.
        self.assertEqual(statuses[()], 1)
        self.assertEqual(statuses[("--filter", "N")], 0)
        self.assertEqual(statuses[("--filter", "X/Y")], 1)
        self.assertEqual(statuses[("--ratchet",)], 1)
        self.assertEqual(statuses[("--gate", "--holdout", "--filter", "N/A")], 1)
        self.assertEqual(statuses[("--verify-judges",)], 1)

    def test_the_lines_of_the_tree_with_every_result(self):
        """The lines themselves, so that both ways cannot be wrong together unseen."""
        rich(self.tree)
        status, out, errors, started = self.both_ways(("--ratchet",))
        self.assertEqual(out.splitlines(), [
            "RATCHET M/A/gone is listed in PASSING.txt and is now MISSING",
            "    the probe is listed as passing but its source is gone",
            "RATCHET M/A/listed_and_differs is listed in PASSING.txt and is now FAIL",
            '    records[0] "v".value: expected 1, got 5',
            "RATCHET M/B/listed_and_traps is listed in PASSING.txt and is now TRAP",
            "    unimplemented: \"UIView.layoutSubviews()\"",
            "RATCHET a holdout probe of M/B that passed no longer passes",
            "conform: ratchet violated (8 probes listed)",
        ])
        status, out, errors, started = self.both_ways(("--holdout",))
        lines = out.splitlines()
        self.assertEqual([line for line in lines if not line.startswith("    ")], [
            "FAIL M/A/differs", "FAIL M/A/listed_and_differs", "FAIL M/B/crashed", "TRAP M/B/listed_and_traps", "NO_GOLDEN M/B/no_golden", "FAIL M/B/no_result",
            "QUARANTINED M/B/quarantined", "TRAP M/B/traps", "FAIL M/C/malformed", "NO_GOLDEN M/C/stale", "FAIL M/C/twin",
            "M/A: public 2/4 PASS (2 FAIL); holdout 1/2 PASS (1 FAIL)",
            "M/B: public 0/6 PASS (2 FAIL, 1 NO_GOLDEN, 1 QUARANTINED, 2 TRAP); holdout 0/1 PASS (1 FAIL)",
            "M/C: public 0/3 PASS (2 FAIL, 1 NO_GOLDEN); holdout 0/0 PASS",
            "N/A: public 1/1 PASS; holdout 1/1 PASS",
            "RATCHET M/A/gone is listed in PASSING.txt and is now MISSING",
            "RATCHET M/A/listed_and_differs is listed in PASSING.txt and is now FAIL",
            "RATCHET M/B/listed_and_traps is listed in PASSING.txt and is now TRAP",
            "RATCHET a holdout probe of M/B that passed no longer passes",
            "conform: 5/18 PASS (8 FAIL, 2 NO_GOLDEN, 1 QUARANTINED, 2 TRAP); not everything passes",
        ])
        self.assertIn("    the golden cannot be read: another entry differs from a name on its path only in letter case (TWIN.json for twin.json)", lines)

    def test_the_verification_prints_the_same_where_it_holds(self):
        provable(self.tree)
        status, out, errors, started = self.both_ways(("--verify-judges",))
        lines = out.splitlines()
        self.assertEqual((status, errors, started), (1, "", 20))
        self.assertEqual(len([line for line in lines if line.startswith("VERIFY (b) ") and ": holds [2 public and 2 holdout passing probes broken]" in line]), 11)
        self.assertEqual(len([line for line in lines if line.startswith("VERIFY (c) ") and ": holds [" in line]), 7)
        self.assertTrue(lines[0].startswith("VERIFY (a) all probes agree over 3 runs on the Mac: FAILS"), lines[0])
        self.assertEqual(lines[-1], "conform: the verification of the judges fails")
        status, out, errors, started = self.both_ways(("--verify-judges", "--json"))
        checks = json.loads(out)["verification"]["checks"]
        self.assertEqual([check["holds"] for check in checks], [False] + [True] * 18)

    def test_a_run_that_writes_leaves_the_same_files(self):
        command = load()
        written = []
        for enabled in (False, True):
            shutil.rmtree(self.tree.root)
            self.tree = type(self.tree)(self.tree.root)
            rich(self.tree)
            judge.KEPT = judge.Reading(clock=later)
            judge.KEPT.enabled = enabled
            out = io.StringIO()
            with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
                statuses = [command.main(["--root", self.tree.root, "--holdout"]), command.main(["--root", self.tree.root, "--filter", "N"]),
                            command.main(["--root", self.tree.root, "--holdout"])]
            written.append((statuses, out.getvalue(), self.tree.files()))
        self.assertEqual(written[0], written[1])
        self.assertEqual(self.tree.listed(), ["M/A/gone", "M/A/listed_and_differs", "M/A/passes", "M/A/passes_too", "M/B/listed_and_traps", "N/A/passes"])
        self.assertEqual(self.tree.status()["total"], {"total": 14, "pass": 3, "fail": 6, "no_golden": 2, "quarantined": 1, "trap": 2})


# ---- the command as a child of this process ----

class Forked(ReadingCase):
    def setUp(self):
        super().setUp()
        self.command = load()
        self.verify = self.command.verify
        provable(self.tree)

    def verify_judges(self, *arguments):
        out, errors = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(errors):
            status = self.command.main(["--verify-judges", "--root", self.tree.root, "--results", self.tree.results] + list(arguments))
        return status, out.getvalue(), errors.getvalue()

    def in_the_child(self, fault):
        """Makes the judge of every command the verification runs do `fault` in place of judging."""
        real = judge.run
        parent = os.getpid()
        patch = unittest.mock.patch.object(judge, "run", lambda root, **options: (fault if os.getpid() != parent else real)(root, **options))
        patch.start()
        self.addCleanup(patch.stop)

    def no_child_is_left(self):
        with self.assertRaises(ChildProcessError):
            os.waitpid(-1, os.WNOHANG)

    def test_the_verification_starts_the_command_anew_for_no_break(self):
        started, forks = [], []
        real, real_forked = subprocess.run, self.command.forked

        def forked(argv, arguments, timeout):
            forks.append((argv, arguments, timeout))
            return real_forked(argv, arguments, timeout)

        with unittest.mock.patch.object(subprocess, "run", lambda argv, **options: started.append(argv) or real(argv, **options)), \
                unittest.mock.patch.object(self.command, "forked", forked):
            status, out, errors = self.verify_judges()
        self.assertEqual((status, errors), (1, ""))
        self.assertEqual([argv for argv in started if argv[0] != "git"], [])
        self.assertIn("VERIFY (c) a holdout probe listed as passing now traps: a ratchet violation: holds", out)
        # The commands are the ones the verification asks for, with its arguments and its time limit.
        work = os.path.join(self.tree.root, *self.verify.WORK)
        broken, copy = os.path.join(work, "broken"), os.path.join(work, "tree")
        self.assertEqual([arguments for _, arguments, _ in forks],
                         [["--root", self.tree.root, "--results", broken, "--holdout", "--no-write", "--json"]] * 11
                         + [["--root", copy, "--holdout", "--json"]] + [["--root", copy, "--ratchet", "--json"]] * 8)
        self.assertEqual({(tuple(argv[:3]), timeout) for argv, _, timeout in forks}, {(tuple(self.verify.COMMAND), self.verify.COMMAND_TIMEOUT)})
        self.no_child_is_left()

    def test_the_command_reads_nothing_again_that_this_process_has_read(self):
        """The eleven commands on broken results judge the goldens and the sources of the tree
        that this process read before it forked them."""
        log = os.path.join(self.directory.name, "read.log")
        real = judge.contents

        def contents(path):
            with open(log, "a") as f:
                f.write("%d %s\n" % (os.getpid(), path))
            return real(path)

        with unittest.mock.patch.object(judge, "contents", contents):
            status, out, errors = self.verify_judges()
        self.assertEqual((status, errors), (1, ""))
        mine, theirs = [], []
        with open(log) as f:
            for line in f:
                process, path = line.rstrip("\n").split(" ", 1)
                (mine if int(process) == os.getpid() else theirs).append(path)
        of_the_tree = lambda paths: [path for path in paths if (path.endswith(".swift") or "/goldens/" in path) and not path.endswith(".txt")
                                     and os.sep + ".build" + os.sep not in path]
        # Six probes, five goldens: each read once by this process, and by no command.
        self.assertEqual(len(of_the_tree(mine)), 11)
        self.assertEqual(len(set(of_the_tree(mine))), 11)
        self.assertGreater(len(theirs), 0)
        self.assertEqual(of_the_tree(theirs), [])

    def test_another_command_is_a_process_started_as_before(self):
        """The stand-ins of the verification's tests, and anything that is not this file."""
        forks = self.command.Forks()
        with unittest.mock.patch.object(self.command, "forked", lambda *arguments: self.fail("forked")):
            done = forks.run([sys.executable, "-c", "import sys; sys.stdout.write(sys.argv[1]); sys.exit(3)", "--json"], stdout=subprocess.PIPE)
            self.assertEqual((done.returncode, done.stdout), (3, b"--json"))
            other = os.path.join(self.tree.root, "conform")
            self.tree.write(other, "import sys\nsys.stdout.write(' '.join(sys.argv[1:]))\n")
            done = forks.run([sys.executable, "-B", other, "--root", self.tree.root, "--json"], stdout=subprocess.PIPE)
            self.assertEqual(done.stdout.decode(), "--root %s --json" % self.tree.root)
        self.assertIs(forks.PIPE, subprocess.PIPE)
        self.assertIs(forks.TimeoutExpired, subprocess.TimeoutExpired)

    def test_what_it_hands_back_is_what_a_process_started_anew_would(self):
        forks = self.command.Forks()
        arguments = ["--root", self.tree.root, "--holdout", "--no-write", "--json"]
        options = dict(stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=HANG_LIMIT)
        mine = forks.run(self.verify.COMMAND + arguments, **options)
        theirs = subprocess.run(self.verify.COMMAND + arguments, **options)
        self.assertEqual((mine.returncode, mine.stdout, mine.stderr), (theirs.returncode, theirs.stdout, theirs.stderr))
        self.assertEqual(mine.returncode, 1)
        self.assertEqual(json.loads(mine.stdout)["areas"]["M/A"]["public"]["pass"], 2)
        # A request the command refuses: the status and the words of the refusal, and no report.
        for refused in (["--root", self.tree.root, "--ratchet", "--gate"], ["--no-such-option"], ["--root", self.tree.root, "--filter", "not a filter"],
                        ["--root", os.path.join(self.tree.root, "nowhere")]):
            mine = forks.run(self.verify.COMMAND + refused, **options)
            theirs = subprocess.run(self.verify.COMMAND + refused, **options)
            self.assertEqual((mine.returncode, mine.stdout), (2, b""), refused)
            self.assertEqual(theirs.returncode, 2, refused)
            self.assertEqual(mine.stderr.splitlines()[-1].split(b": ", 1)[1], theirs.stderr.splitlines()[-1].split(b": ", 1)[1], refused)
        self.no_child_is_left()

    def test_what_the_caller_had_not_yet_written_is_written_once(self):
        """The child leaves the caller's streams alone, and the caller's are the caller's again."""
        path = os.path.join(self.directory.name, "out")
        before = sys.stdout, sys.stderr, self.verify.subprocess
        with open(path, "w") as stream, contextlib.redirect_stdout(stream):
            stream.write("not yet written\n")
            status = self.command.main(["--verify-judges", "--root", self.tree.root, "--results", self.tree.results])
            stream.write("the end\n")
        self.assertEqual((sys.stdout, sys.stderr, self.verify.subprocess), before)
        self.assertIs(self.verify.subprocess, subprocess)
        with open(path) as f:
            lines = f.read().splitlines()
        self.assertEqual(status, 1)
        self.assertEqual((lines[0], lines[-1], len(lines)), ("not yet written", "the end", 23), lines)
        self.assertEqual(lines.count("conform: the verification of the judges fails"), 1)

    def test_a_command_that_fails_inside_gives_no_verdict(self):
        """What ends a process with a traceback: status 4, and no line of a verification."""
        def fault(root, **options):
            raise RuntimeError("the judge broke")

        self.in_the_child(fault)
        status, out, errors = self.verify_judges()
        self.assertEqual((status, out), (4, ""))
        self.assertIn("conform: the verification of the judges could not be carried out: tools/conform printed no report on the results of the break "
                      "integer_off_by_one (status 1)", errors)
        self.assertIn("RuntimeError: the judge broke", errors)
        self.assertIs(self.verify.subprocess, subprocess)
        self.no_child_is_left()

    def test_a_child_never_comes_back_into_the_callers_code(self):
        """Whatever the command raises, the child ends there: this test goes on once, in this process."""
        parent = os.getpid()
        for raised in (SystemExit(7), SystemExit("refused"), KeyboardInterrupt(), GeneratorExit(), MemoryError()):
            def fault(root, **options):
                raise raised

            with unittest.mock.patch.object(judge, "run", lambda root, **options: fault(root, **options)):
                done = self.command.forked(["conform"], ["--root", self.tree.root, "--no-write", "--json"], 60)
            self.assertEqual(os.getpid(), parent)
            self.assertEqual((done.returncode, done.stdout), (7 if raised.args == (7,) else 1, b""), raised)
            # What the interpreter would print of it at the end of a process.
            said = {SystemExit: b"", KeyboardInterrupt: b"KeyboardInterrupt", GeneratorExit: b"GeneratorExit", MemoryError: b"MemoryError"}[type(raised)]
            self.assertIn(b"refused\n" if raised.args == ("refused",) else said, done.stderr, raised)
        self.no_child_is_left()

    def test_a_command_that_cannot_judge_the_tree_gives_no_verdict(self):
        def fault(root, **options):
            raise judge.ConformError("the tree is unusable")

        self.in_the_child(fault)
        status, out, errors = self.verify_judges()
        self.assertEqual((status, out), (4, ""))
        self.assertIn("could not be carried out: tools/conform ended with status 2 on the results of the break integer_off_by_one: conform: the tree is unusable", errors)

    def test_a_command_that_a_signal_ends_gives_no_verdict(self):
        def fault(root, **options):
            os.kill(os.getpid(), signal.SIGKILL)

        self.in_the_child(fault)
        status, out, errors = self.verify_judges()
        self.assertEqual((status, out), (4, ""))
        self.assertIn("could not be carried out: tools/conform ended with status -9 on the results of the break integer_off_by_one", errors)
        self.no_child_is_left()

    def test_a_command_that_does_not_end_is_killed(self):
        def fault(root, **options):
            time.sleep(HANG_LIMIT)

        self.in_the_child(fault)
        started = time.monotonic()
        with unittest.mock.patch.object(self.verify, "COMMAND_TIMEOUT", 1):  # limit: the command that never ends runs it out
            status, out, errors = self.verify_judges()
        self.assertLess(time.monotonic() - started, 30)  # limit: asserts how soon the judge answers
        self.assertEqual((status, out), (4, ""))
        self.assertIn("could not be carried out: tools/conform did not end within 1 seconds on the results of the break integer_off_by_one", errors)
        self.assertIs(self.verify.subprocess, subprocess)
        self.no_child_is_left()

    def test_a_report_of_any_size_is_handed_back_whole(self):
        """More than a pipe holds: the child is never left waiting for a reader."""
        for index in range(800):
            self.tree.probe("M/Many/differs_%d" % index, actual=2)
        done = self.command.forked(["conform"], ["--root", self.tree.root, "--no-write", "--json"], 120)
        self.assertEqual(done.returncode, 1)
        self.assertGreater(len(done.stdout), 65536)
        self.assertEqual(json.loads(done.stdout)["areas"]["M/Many"]["public"]["fail"], 800)


if __name__ == "__main__":
    unittest.main()
