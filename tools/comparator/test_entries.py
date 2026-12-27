# SPDX-License-Identifier: Apache-2.0
"""Tests of what the judge does with every kind of file-system entry it can meet where it expects
a file or a directory (.claude/agents/nashi-implementer.md R49; tools/comparator/README.md, "Entries
that are not regular files" and "A tree that cannot be judged").

Every run goes through the tools/conform command line with a time limit, so an entry that is
opened and waited for (a FIFO) fails its test instead of hanging the run."""
from contextlib import redirect_stderr
import io
import json
import os
import socket
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "harness"))
from hang_limit import HANG_LIMIT

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import judge  # noqa: E402
from test_conform import ALL_MODES, CONFORM, GATE, SECRET, Case, Tree  # noqa: E402

PUBLIC, HOLDOUT = judge.PUBLIC, judge.HOLDOUT
TIME_LIMIT = HANG_LIMIT
PROBES = {PUBLIC: "conformance/probes", HOLDOUT: "conformance/holdout"}


def run(tree, *args):
    """tools/conform over the tree: (exit code, output). A run that blocks fails the test."""
    try:
        proc = subprocess.run([sys.executable, "-B", CONFORM, "--root", tree.root] + list(args), text=True, capture_output=True,
                              stdin=subprocess.DEVNULL, timeout=TIME_LIMIT)
    except subprocess.TimeoutExpired:
        raise AssertionError("tools/conform %s did not finish: it waits for an entry it must not open" % " ".join(args))
    if "Traceback" in proc.stderr:
        raise AssertionError("tools/conform crashed:\n" + proc.stderr)
    return proc.returncode, proc.stdout + proc.stderr


def fifo(path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    os.mkfifo(path)


def unix_socket(test, path):
    """A socket at `path`. Its address is given relative to its directory, because an address has
    a length limit that a temporary path may exceed."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    server = socket.socket(socket.AF_UNIX)
    test.addCleanup(server.close)
    here = os.getcwd()
    os.chdir(os.path.dirname(path))
    try:
        server.bind(os.path.basename(path))
    finally:
        os.chdir(here)


def directory(path):
    os.makedirs(path)


def remove(path):
    if os.path.isdir(path) and not os.path.islink(path):
        os.rmdir(path)
    else:
        os.remove(path)


class Entries(Case):
    def setUp(self):
        super().setUp()
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/" + SECRET, HOLDOUT)
        self.elsewhere = self.tree.path("elsewhere")

    def makers(self, valid=None):
        """(name, make(path)) for every kind of entry that is not a regular file. `valid` is the
        path of a file that would be accepted in the entry's place, for the link to point at."""
        kinds = [("a FIFO", fifo), ("a socket", lambda path: unix_socket(self, path)), ("a directory", directory),
                 ("a dangling link", lambda path: os.symlink(os.path.join(self.elsewhere, "nothing"), path)),
                 ("a link to a directory", lambda path: os.symlink(self.tree.path("conformance"), path))]
        if valid is not None:
            kinds.append(("a link to a good file", lambda path: os.symlink(valid, path)))
        return kinds

    def unusable(self, expect, *modes):
        for args in modes or ALL_MODES:
            code, out = run(self.tree, *args)
            self.assertEqual(code, 2, (args, out))
            self.assertIn(expect, out, args)
            self.assertNotIn(SECRET, out, args)

    def usable(self, *modes):
        for args in modes or ALL_MODES:
            code, out = run(self.tree, *args)
            self.assertEqual(code, 0, (args, out))

    def result(self, probe_id):
        """The verdict on a public probe, through the command line: a FIFO that is opened must
        end the command at its time limit, not hold this process."""
        code, report = self.counts()
        (entry,) = [probe for probe in report["probes"] if probe["id"] == probe_id]
        return entry["result"], entry["details"]

    def counts(self, *args):
        code, out = run(self.tree, "--json", "--no-write", *args)
        return code, json.loads(out)


class ProbeTrees(Entries):
    def test_a_swift_name_that_is_not_a_regular_file_stops_every_mode_and_is_never_opened(self):
        for kind in (PUBLIC, HOLDOUT):
            for name, make in (("a FIFO", fifo), ("a socket", lambda path: unix_socket(self, path))):
                with self.subTest(set=kind, entry=name):
                    path = self.tree.source("M/A/extra", kind)
                    make(path)
                    self.unusable("conformance/probes/M/A/extra.swift is not a regular file" if kind == PUBLIC
                                  else "a path of the holdout under M/A is not a regular file")
                    remove(path)
        self.usable()

    def test_a_listed_probe_whose_source_became_a_fifo_does_not_keep_passing(self):
        self.assertEqual(run(self.tree, "--holdout")[0], 0)
        for kind, probe_id in ((PUBLIC, "M/A/p"), (HOLDOUT, "M/A/" + SECRET)):
            path = self.tree.source(probe_id, kind)
            os.rename(path, path + ".away")
            fifo(path)
            self.unusable("is not a regular file")
            remove(path)
            os.rename(path + ".away", path)
        self.usable()

    def test_a_directory_named_like_a_probe_stops_every_mode(self):
        for kind in (PUBLIC, HOLDOUT):
            for parts in (("M", "A", "d.swift"), ("M", "B.swift"), ("X.swift",)):
                with self.subTest(set=kind, parts=parts):
                    path = self.tree.path(*judge.PROBE_DIRS[kind], *parts)
                    # A probe at a usable place inside it must not be judged through it either.
                    self.tree.write(os.path.join(path, "inner.swift"), "x")
                    self.unusable("is a directory; probes are regular files")
                    os.remove(os.path.join(path, "inner.swift"))
                    os.rmdir(path)
        self.usable()

    def test_an_empty_directory_named_like_a_probe_stops_every_mode(self):
        path = self.tree.source("M/A/d")
        os.makedirs(path)
        self.unusable("conformance/probes/M/A/d.swift is a directory; probes are regular files")

    def test_the_extension_in_another_case_stops_every_mode(self):
        for kind in (PUBLIC, HOLDOUT):
            for suffix in (".SWIFT", ".Swift", ".sWIFT"):
                with self.subTest(set=kind, suffix=suffix):
                    path = self.tree.path(*judge.PROBE_DIRS[kind], "M", "A", "other" + suffix)
                    self.tree.write(path, "x")
                    self.unusable("conformance/probes/M/A/other%s does not spell the extension of a probe as .swift" % suffix if kind == PUBLIC
                                  else "a path of the holdout under M/A does not spell the extension")
                    os.remove(path)
        self.usable()

    def test_an_extension_that_only_case_folding_makes_swift_is_refused_too(self):
        path = self.tree.path("conformance", "probes", "M", "A", "other.\u017fwift")
        self.tree.write(path, "x")
        self.unusable("does not spell the extension of a probe as .swift")
        os.remove(path)
        self.usable()

    def test_the_extension_in_another_case_is_refused_whatever_the_entry_is(self):
        for name, make in self.makers():
            with self.subTest(entry=name):
                path = self.tree.path("conformance", "probes", "M", "A", "other.SWIFT")
                make(path)
                self.unusable("conformance/probes/M/A/other.SWIFT")
                remove(path)

    def test_names_that_differ_only_in_case_stop_every_mode(self):
        # Each pair is (the entry added, how it is made); its twin exists already or is made first.
        write = lambda path: self.tree.write(path, "x")
        for kind in (PUBLIC, HOLDOUT):
            top = self.tree.path(*judge.PROBE_DIRS[kind])
            name = "p" if kind == PUBLIC else SECRET
            for parts, make in ((("M", "A", name.upper() + ".swift"), write),      # two probes
                                (("M", "a"), directory),                             # two areas
                                (("m",), directory),                                 # two modules
                                (("M", "a"), write),                                 # an area and a plain file
                                (("M", "A", name.upper() + ".SWIFT"), write),        # a probe and a misspelled one
                                (("M", "A", name.upper() + ".swift"), fifo)):        # a probe and a FIFO
                with self.subTest(set=kind, parts=parts):
                    path = os.path.join(top, *parts)
                    make(path)
                    self.unusable("differ only in case")
                    remove(path)
        self.usable()

    def test_the_public_twins_are_named_and_the_holdout_ones_are_not(self):
        self.tree.write(self.tree.source("M/A/P"), "x")
        code, out = run(self.tree)
        self.assertEqual(code, 2)
        self.assertIn("conformance/probes/M/A holds names that differ only in case (P.swift, p.swift)", out)
        os.remove(self.tree.source("M/A/P"))
        self.tree.write(self.tree.source("M/A/" + SECRET.upper(), HOLDOUT), "x")
        code, out = run(self.tree)
        self.assertEqual(code, 2)
        self.assertIn("a path of the holdout under M/A holds names that differ only in case;", out)
        self.assertNotIn(SECRET.upper(), out)

    def test_plain_files_that_differ_only_in_case_are_not_probes_and_pass(self):
        for kind in (PUBLIC, HOLDOUT):
            for name in ("notes.md", "NOTES.md"):
                self.tree.write(self.tree.path(*judge.PROBE_DIRS[kind], "M", "A", name), "x")
        self.usable()

    def test_ids_of_the_two_sets_that_differ_only_in_case_stop_every_mode(self):
        with tempfile.TemporaryDirectory() as directory:
            self.tree = Tree(directory)
            self.tree.probe("M/A/" + SECRET, HOLDOUT)
            self.tree.probe("m/a/" + SECRET.upper())
            self.unusable("probe ids of the public set and the holdout differ only in case, in: m/a")
            os.remove(self.tree.source("m/a/" + SECRET.upper()))
            self.tree.probe("m/a/other")
            self.usable(("--no-write",), ("--holdout", "--no-write"))

    def test_entries_that_are_not_probes_are_passed_over_and_never_opened(self):
        for kind in (PUBLIC, HOLDOUT):
            top = self.tree.path(*judge.PROBE_DIRS[kind])
            for parts in (("M", "A", "pipe"), ("pipe",), ("M", "A", "p.swift.bak"), ("M", "A", "swift")):
                fifo(os.path.join(top, *parts))
            unix_socket(self, os.path.join(top, "M", "A", "sock"))
            self.tree.write(os.path.join(top, "M", "A", "notes.txt"), "x")
        self.usable()
        code, report = self.counts("--holdout")
        self.assertEqual(report["areas"]["M/A"]["public"]["total"], 1)
        self.assertEqual(report["areas"]["M/A"]["holdout"]["total"], 1)

    def test_hidden_entries_of_every_kind_are_skipped_and_never_opened(self):
        for kind in (PUBLIC, HOLDOUT):
            top = self.tree.path(*judge.PROBE_DIRS[kind])
            for index, (name, make) in enumerate(self.makers(valid=self.tree.source("M/A/p"))):
                make(os.path.join(top, "M", "A", ".hidden%d.swift" % index))
                make(os.path.join(top, ".top%d" % index))
            self.tree.write(os.path.join(top, ".M", "A", "x.SWIFT"), "x")
            self.tree.write(os.path.join(top, "M", ".A", "P.swift"), "x")
            self.tree.write(os.path.join(top, "M", "A", ".P.swift"), "x")
        self.usable()
        code, report = self.counts("--holdout")
        self.assertEqual([probe["id"] for probe in report["probes"]], ["M/A/p"])
        self.assertEqual(report["areas"]["M/A"]["holdout"]["total"], 1)

    def test_a_name_with_a_line_break_is_not_a_probe_and_is_reported_on_one_line(self):
        for kind in (PUBLIC, HOLDOUT):
            path = self.tree.path(*judge.PROBE_DIRS[kind], "M", "A", "n\n.swift")
            self.tree.write(path, "x")
            code, out = run(self.tree)
            self.assertEqual(code, 2, out)
            self.assertIn("is not at <Module>/<Area>/<name>.swift", out)
            self.assertEqual(len(out.strip().split("\n")), 1, out)
            if kind == PUBLIC:
                self.assertIn("conformance/probes/M/A/n\\u{a}.swift", out)
            os.remove(path)
        for parts in (("M\n", "A", "p.swift"), ("M", "A\n", "p.swift")):
            path = self.tree.path("conformance", "probes", *parts)
            self.tree.write(path, "x")
            self.unusable("is not at <Module>/<Area>/<name>.swift")
            os.remove(path)
            os.rmdir(os.path.dirname(path))

    def test_a_module_and_an_area_start_with_a_letter(self):
        for probe_id in ("1M/A/p", "M/1A/p", "_M/A/p", "M/_A/p", "Mé/A/p", "M/A/pé"):
            with self.subTest(id=probe_id):
                self.tree.write(self.tree.source(probe_id), "x")
                self.unusable("conformance/probes/%s.swift is not at <Module>/<Area>/<name>.swift" % probe_id)
                os.remove(self.tree.source(probe_id))
        self.tree.probe("M1/A_2/1_p")
        self.usable(("--no-write",), ("--filter", "M1/A_2/1_p", "--no-write"))
        for bad in ("1M", "M/1A", "_M/A", "M/A\n"):
            self.unusable("is not <Module>[/<Area>[/<name>]]", ("--filter", bad))
        for line in ("1M/A/p", "M/_A/p"):
            self.tree.write(self.tree.path("conformance", "quarantine.txt"), line + "\n")
            self.unusable("conformance/quarantine.txt:1:")

    def test_the_probe_trees_themselves(self):
        for kind in (PUBLIC, HOLDOUT):
            top = self.tree.path(*judge.PROBE_DIRS[kind])
            os.rename(top, top + "-real")
            for name, make in (("a FIFO", fifo), ("a socket", lambda path: unix_socket(self, path)),
                               ("a dangling link", lambda path: os.symlink(top + "-none", path)),
                               ("a link to the tree", lambda path: os.symlink(top + "-real", path))):
                with self.subTest(set=kind, entry=name):
                    make(top)
                    self.unusable("%s is not a directory" % PROBES[kind])
                    remove(top)
            os.rename(top + "-real", top)
        self.usable()


class Documents(Entries):
    """A golden and a Linux result: the probe they belong to fails, and only that probe."""

    def setUp(self):
        super().setUp()
        self.tree.probe("M/A/other")
        self.tree.probe("M/A/hother", HOLDOUT)

    def stand_in(self, probe_id, kind, side):
        """Move the probe's good golden or result elsewhere; returns (its path, where it went)."""
        path = (self.tree.golden_path if side == "golden" else self.tree.result_path)(probe_id, kind)
        kept = os.path.join(self.elsewhere, kind, side + ".json")
        os.makedirs(os.path.dirname(kept), exist_ok=True)
        os.rename(path, kept)
        return path, kept

    def assert_only_that_probe_fails(self, kind, side, entry):
        code, report = self.counts("--holdout")
        where = (kind, side, entry)
        self.assertEqual(code, 1, where)
        other = HOLDOUT if kind == PUBLIC else PUBLIC
        self.assertEqual(report["areas"]["M/A"][kind], dict(judge.empty_counts(), total=2, **{"pass": 1, "fail": 1}), where)
        self.assertEqual(report["areas"]["M/A"][other], dict(judge.empty_counts(), total=2, **{"pass": 2}), where)
        results = {probe["id"]: probe for probe in report["probes"]}
        self.assertEqual(results["M/A/other"]["result"], "PASS", where)
        if kind == PUBLIC:
            self.assertEqual(results["M/A/p"]["result"], "FAIL", where)
            self.assertIn("cannot be read", results["M/A/p"]["details"][0], where)
        self.assertNotIn(SECRET, json.dumps(report))
        self.assertEqual(run(self.tree, *GATE)[0], 1, where)

    def test_a_golden_or_result_that_is_not_a_regular_file_fails_its_probe(self):
        for kind, probe_id in ((PUBLIC, "M/A/p"), (HOLDOUT, "M/A/" + SECRET)):
            for side in ("golden", "result"):
                path, kept = self.stand_in(probe_id, kind, side)
                for entry, make in self.makers(valid=kept):
                    with self.subTest(set=kind, side=side, entry=entry):
                        make(path)
                        self.assert_only_that_probe_fails(kind, side, entry)
                        remove(path)
                os.rename(kept, path)
        self.usable()

    def test_the_details_say_what_the_entry_is(self):
        for entry, make, expect in (("FIFO", fifo, "it is a FIFO, not a regular file"), ("directory", directory, "it is a directory, not a regular file"),
                                    ("socket", lambda path: unix_socket(self, path), "it is a socket, not a regular file")):
            for side, name in (("golden", "golden"), ("result", "Linux result")):
                path, kept = self.stand_in("M/A/p", PUBLIC, side)
                make(path)
                self.assertEqual(self.result("M/A/p"), ("FAIL", ["the %s cannot be read: %s" % (name, expect)]))
                remove(path)
                os.symlink(kept, path)
                self.assertEqual(self.result("M/A/p"), ("FAIL", ["the %s cannot be read: it is a symbolic link, not a regular file" % name]))
                remove(path)
                os.rename(kept, path)
        self.assertEqual(self.result("M/A/p"), ("PASS", []))

    def test_a_linked_golden_is_not_no_golden(self):
        """NO_GOLDEN asks for an oracle run; an entry that is there and is no golden is a failure."""
        path, kept = self.stand_in("M/A/p", PUBLIC, "golden")
        self.assertEqual(self.result("M/A/p")[0], "NO_GOLDEN")
        for target in (kept, os.path.join(self.elsewhere, "nothing")):
            os.symlink(target, path)
            self.assertEqual(self.result("M/A/p")[0], "FAIL")
            os.remove(path)

    def test_a_document_below_a_linked_or_replaced_directory_fails_its_probes(self):
        for kind in (PUBLIC, HOLDOUT):
            for side, base in (("golden", self.tree.path(*judge.GOLDEN_DIRS[kind])), ("result", os.path.join(self.tree.results, *judge.RESULT_DIRS[kind]))):
                for parts in (("M",), ("M", "A")):
                    real = os.path.join(base, *parts)
                    kept = os.path.join(self.elsewhere, "moved")
                    os.makedirs(self.elsewhere, exist_ok=True)
                    os.rename(real, kept)
                    for entry, make in (("a link to the directory", lambda path: os.symlink(kept, path)), ("a FIFO", fifo),
                                        ("a file", lambda path: self.tree.write(path, "x"))):
                        with self.subTest(set=kind, side=side, parts=parts, entry=entry):
                            make(real)
                            code, report = self.counts("--holdout")
                            self.assertEqual(code, 1)
                            other = HOLDOUT if kind == PUBLIC else PUBLIC
                            self.assertEqual(report["areas"]["M/A"][kind], dict(judge.empty_counts(), total=2, fail=2))
                            self.assertEqual(report["areas"]["M/A"][other], dict(judge.empty_counts(), total=2, **{"pass": 2}))
                            remove(real)
                    os.rename(kept, real)
        self.usable()

    def test_a_listed_probe_whose_document_became_a_link_violates_the_ratchet(self):
        self.assertEqual(run(self.tree, "--holdout")[0], 0)
        for kind, probe_id in ((PUBLIC, "M/A/p"), (HOLDOUT, "M/A/" + SECRET)):
            for side in ("golden", "result"):
                path, kept = self.stand_in(probe_id, kind, side)
                os.symlink(kept, path)
                code, out = run(self.tree, "--ratchet")
                self.assertEqual(code, 1, out)
                self.assertIn("RATCHET", out)
                self.assertNotIn(SECRET, out)
                os.remove(path)
                os.rename(kept, path)
        self.assertEqual(run(self.tree, "--ratchet")[0], 0)

    def test_a_document_is_found_only_under_its_exact_name(self):
        for side, absent in (("golden", "NO_GOLDEN"), ("result", "FAIL")):
            path = (self.tree.golden_path if side == "golden" else self.tree.result_path)("M/A/p")
            for other in (os.path.join(os.path.dirname(path), ".p.json"), path + ".bak"):
                with self.subTest(side=side, name=os.path.basename(other)):
                    os.rename(path, other)
                    result, details = self.result("M/A/p")
                    self.assertEqual(result, absent)
                    self.assertEqual(details, [] if side == "golden" else ["there is no Linux result for this probe"])
                    os.rename(other, path)
        self.assertEqual(self.result("M/A/p")[0], "PASS")

    def test_a_document_under_another_letter_case_is_reported_and_fails_its_probe(self):
        """.claude/agents/nashi-implementer.md R49: neither NO_GOLDEN, which asks for an oracle run, nor a silent miss."""
        for side, name in (("golden", "golden"), ("result", "Linux result")):
            path = (self.tree.golden_path if side == "golden" else self.tree.result_path)("M/A/p")
            for spelling in ("p.JSON", "P.json", "P.JSON"):
                with self.subTest(side=side, name=spelling):
                    other = os.path.join(os.path.dirname(path), spelling)
                    os.rename(path, other)
                    self.assertEqual(self.result("M/A/p"), ("FAIL", [
                        "the %s cannot be read: another entry differs from a name on its path only in letter case (%s for p.json)" % (name, spelling)]))
                    self.assert_only_that_probe_fails(PUBLIC, side, spelling)
                    os.rename(other, path)
        self.assertEqual(self.result("M/A/p"), ("PASS", []))

    def test_a_case_twin_beside_a_document_fails_its_probe_and_is_never_opened(self):
        for kind, probe_id in ((PUBLIC, "M/A/p"), (HOLDOUT, "M/A/" + SECRET)):
            for side in ("golden", "result"):
                path = (self.tree.golden_path if side == "golden" else self.tree.result_path)(probe_id, kind)
                name = os.path.basename(path)
                twins = [(name[:-len(".json")] + ".JSON", fifo), (name.upper(), fifo), (name.capitalize(), lambda twin: self.tree.write(twin, "{}")),
                         (name.capitalize(), lambda twin: os.symlink(path, twin)), (name.capitalize(), directory)]
                for spelling, make in twins:
                    with self.subTest(set=kind, side=side, name=spelling if kind == PUBLIC else None):
                        twin = os.path.join(os.path.dirname(path), spelling)
                        make(twin)
                        self.assert_only_that_probe_fails(kind, side, spelling)
                        for args in ALL_MODES:
                            self.assertNotIn(SECRET.casefold(), run(self.tree, *args)[1].casefold())
                        if kind == PUBLIC:
                            self.assertIn("(%s for %s)" % (spelling, name), self.result(probe_id)[1][0])
                        remove(twin)
        self.usable()

    def test_another_spelling_of_a_directory_on_the_way_fails_the_probes_below_it(self):
        ways = [(kind, side, base, parts)
                for kind in (PUBLIC, HOLDOUT)
                for side, base in (("golden", self.tree.path(*judge.GOLDEN_DIRS[kind])), ("result", os.path.join(self.tree.results, *judge.RESULT_DIRS[kind])))
                for parts in (("M",), ("M", "A"))]
        ways.append((HOLDOUT, "result", self.tree.results, ("_holdout",)))
        for kind, side, base, parts in ways:
            real = os.path.join(base, *parts)
            other = os.path.join(os.path.dirname(real), parts[-1].swapcase())
            for entry in ("in its place", "beside it as a directory", "beside it as a FIFO"):
                with self.subTest(set=kind, side=side, parts=parts, entry=entry):
                    if entry == "in its place":
                        os.rename(real, other)
                    else:
                        (directory if "directory" in entry else fifo)(other)
                    code, report = self.counts("--holdout")
                    self.assertEqual(code, 1)
                    kept = HOLDOUT if kind == PUBLIC else PUBLIC
                    self.assertEqual(report["areas"]["M/A"][kind], dict(judge.empty_counts(), total=2, fail=2))
                    self.assertEqual(report["areas"]["M/A"][kept], dict(judge.empty_counts(), total=2, **{"pass": 2}))
                    if kind == PUBLIC:
                        self.assertIn("only in letter case (%s for %s)" % (parts[-1].swapcase(), parts[-1]), self.result("M/A/p")[1][0])
                    self.assertEqual(run(self.tree, *GATE)[0], 1)
                    if entry == "in its place":
                        os.rename(other, real)
                    else:
                        remove(other)
        self.usable()

    def test_a_listed_probe_whose_document_got_another_spelling_violates_the_ratchet(self):
        self.assertEqual(run(self.tree, "--holdout")[0], 0)
        for kind, probe_id in ((PUBLIC, "M/A/p"), (HOLDOUT, "M/A/" + SECRET)):
            for side in ("golden", "result"):
                path = (self.tree.golden_path if side == "golden" else self.tree.result_path)(probe_id, kind)
                twin = path[:-len(".json")] + ".JSON"
                for make, undo in ((lambda: self.tree.write(twin, "{}"), lambda: os.remove(twin)), (lambda: os.rename(path, twin), lambda: os.rename(twin, path))):
                    make()
                    code, out = run(self.tree, "--ratchet")
                    self.assertEqual(code, 1, out)
                    self.assertIn("RATCHET", out)
                    self.assertNotIn(SECRET, out)
                    undo()
        self.assertEqual(run(self.tree, "--ratchet")[0], 0)

    def test_a_directory_whose_names_cannot_be_listed_fails_its_probes(self):
        if os.geteuid() == 0:
            self.skipTest("the superuser lists every directory")
        for base in (self.tree.path("conformance", "goldens", "M", "A"), os.path.join(self.tree.results, "M", "A")):
            os.chmod(base, 0o300)
            self.addCleanup(os.chmod, base, 0o755)
            code, report = self.counts()
            self.assertEqual((code, report["areas"]["M/A"]["public"]["fail"]), (1, 2))
            self.assertIn("cannot be read: Permission denied", self.result("M/A/p")[1][0])
            os.chmod(base, 0o755)
        self.usable()

    def test_other_entries_beside_the_documents_are_never_opened(self):
        for base in (self.tree.path("conformance", "goldens", "M", "A"), os.path.join(self.tree.results, "M", "A")):
            fifo(os.path.join(base, "pipe.json"))
            fifo(os.path.join(base, "p.json.bak"))
            fifo(os.path.join(base, ".p.json"))
            os.symlink(os.path.join(self.elsewhere, "nothing"), os.path.join(base, "absent.json"))
        self.usable()

    def test_the_results_directory_may_be_reached_through_a_link_and_nothing_below_it(self):
        real = os.path.join(self.elsewhere, "results")
        os.makedirs(self.elsewhere)
        os.rename(self.tree.results, real)
        os.symlink(real, self.tree.results)
        self.usable(("--no-write",), ("--holdout", "--no-write"), ("--results", self.tree.results), GATE)
        os.rename(os.path.join(real, "M"), os.path.join(self.elsewhere, "M"))
        os.symlink(os.path.join(self.elsewhere, "M"), os.path.join(real, "M"))
        code, report = self.counts()
        self.assertEqual((code, report["areas"]["M/A"]["public"]["fail"]), (1, 2))

    def test_a_results_directory_that_is_not_a_directory(self):
        for name, make in (("a FIFO", fifo), ("a file", lambda path: self.tree.write(path, "x")),
                           ("a dangling link", lambda path: os.symlink(os.path.join(self.elsewhere, "nothing"), path))):
            with self.subTest(entry=name):
                path = self.tree.path("given")
                make(path)
                self.unusable("the results directory", ("--results", path), ("--results", path, "--holdout"))
                remove(path)
                os.rename(self.tree.results, self.tree.results + "-away")
                make(self.tree.results)
                code, report = self.counts("--holdout")
                self.assertEqual(code, 1)
                self.assertEqual(report["areas"]["M/A"]["public"]["fail"], 2)
                self.assertEqual(report["areas"]["M/A"]["holdout"]["fail"], 2)
                remove(self.tree.results)
                os.rename(self.tree.results + "-away", self.tree.results)


class ListsAndStatus(Entries):
    """quarantine.txt, the lists of passing probes, and STATUS.json: every mode stops."""

    def setUp(self):
        super().setUp()
        self.assertEqual(run(self.tree, "--holdout")[0], 0)
        self.tree.quarantine()
        self.files = (judge.PASSING_FILES[PUBLIC], judge.PASSING_FILES[HOLDOUT], judge.QUARANTINE_FILE, judge.STATUS_FILE)

    def test_a_list_or_status_that_is_not_a_regular_file_stops_every_mode(self):
        for parts in self.files:
            path = self.tree.path(*parts)
            kept = os.path.join(self.elsewhere, parts[-1])
            os.makedirs(self.elsewhere, exist_ok=True)
            os.rename(path, kept)
            for entry, make in self.makers(valid=kept):
                with self.subTest(file="/".join(parts), entry=entry):
                    make(path)
                    before = self.tree.read("elsewhere", parts[-1])
                    self.unusable("%s cannot be read" % "/".join(parts))
                    self.assertTrue(os.path.lexists(path))
                    self.assertEqual(self.tree.read("elsewhere", parts[-1]), before)
                    remove(path)
            os.rename(kept, path)
        self.usable()

    def test_the_diagnostic_says_what_the_entry_is(self):
        path = self.tree.path(*judge.PASSING_FILES[PUBLIC])
        os.rename(path, path + ".real")
        os.symlink(path + ".real", path)
        self.unusable("conformance/PASSING.txt cannot be read: it is a symbolic link, not a regular file")
        os.remove(path)
        fifo(path)
        self.unusable("conformance/PASSING.txt cannot be read: it is a FIFO, not a regular file")

    def test_optional_library_list_refuses_nonregular_entries(self):
        parts = judge.optional_libraries.AREAS
        path = self.tree.path(*parts)
        label = "/".join(parts)
        kept = self.tree.path("optional-libraries")
        self.tree.write(kept, "M/A libheif\n")
        for entry, make in self.makers(valid=kept):
            with self.subTest(entry=entry):
                make(path)
                self.unusable(label + ":", *ALL_MODES, ("--optional-libraries",))
                remove(path)

        # Creating a device node requires privileges. Report the real device's metadata
        # at the fixture's path, which must be rejected before the reader opens it.
        self.tree.write(path, "M/A libheif\n")
        device = os.lstat(os.devnull)
        lstat = os.lstat

        def entry_stat(name, *args, **kwargs):
            return device if name == path else lstat(name, *args, **kwargs)

        with patch.object(judge.os, "lstat", side_effect=entry_stat):
            with self.assertRaisesRegex(judge.ConformError, label + ": it is a device, not a regular file"):
                judge.optional_areas(self.tree.root, required=True)
        self.usable()

    def test_a_plain_run_writes_nothing_through_a_link(self):
        """The list a link points at would otherwise grow by what this tree passes."""
        for parts in (judge.PASSING_FILES[PUBLIC], judge.PASSING_FILES[HOLDOUT], judge.STATUS_FILE):
            path = self.tree.path(*parts)
            target = os.path.join(self.elsewhere, parts[-1])
            os.makedirs(self.elsewhere, exist_ok=True)
            os.rename(path, target)
            self.tree.write(target, "" if parts[-1] != "STATUS.json" else self.tree.read("elsewhere", parts[-1]))
            before = self.tree.read("elsewhere", parts[-1])
            os.symlink(target, path)
            self.assertEqual(run(self.tree, "--holdout")[0], 2)
            self.assertEqual(self.tree.read("elsewhere", parts[-1]), before)
            self.assertTrue(os.path.islink(path))
            os.remove(path)
            os.rename(target, path)

    def test_another_spelling_of_a_name_the_comparator_reads_stops_every_mode(self):
        cases = ((("conformance",), "passing.txt", "PASSING.txt"), (("conformance",), "Quarantine.txt", "quarantine.txt"),
                 (("conformance",), "status.json", "STATUS.json"), (("conformance",), "STATUS.JSON", "STATUS.json"),
                 (("conformance",), "Probes", "probes"), (("conformance",), "HOLDOUT", "holdout"), (("conformance",), "Goldens", "goldens"),
                 (("conformance", "goldens"), "_Holdout", "_holdout"), (("conformance", "goldens", "_holdout"), "passing.txt", "PASSING.txt"))
        for parts, name, expected in cases:
            for entry, make in (("a file", lambda path: self.tree.write(path, "")), ("a directory", directory), ("a FIFO", fifo)):
                with self.subTest(name=name, entry=entry):
                    path = self.tree.path(*parts, name)
                    make(path)
                    self.unusable("%s/%s differs only in case from %s" % ("/".join(parts), name, expected))
                    remove(path)
        self.usable()

    def test_a_varying_list_must_be_a_regular_file_with_its_exact_name(self):
        modes = (("--holdout",),)
        for parts in judge.VARYING_FILES.values():
            path = self.tree.path(*parts)
            for entry, make in self.makers(valid=self.tree.path(*judge.PASSING_FILES[PUBLIC])):
                with self.subTest(path=parts, entry=entry):
                    make(path)
                    self.unusable("/".join(parts) + " cannot be read", *modes)
                    remove(path)
            variant = self.tree.path(*parts[:-1], "varying.txt")
            fifo(variant)
            self.unusable("differs only in case from VARYING.txt", *modes)
            remove(variant)
            fifo(self.tree.path(*parts[:-1], ".VARYING.txt.swp"))
        self.usable(*modes)

    def test_varying_list_rejects_malformed_or_duplicate_evidence_without_disclosing_ids(self):
        for kind, parts in judge.VARYING_FILES.items():
            name = "M/A/" + (SECRET if kind == HOLDOUT else "p")
            good = name + " 2026-12-13 3 2\n"
            for content in (good + good, good.rstrip(), name + " 2026-02-30 3 2\n",
                            name + " 2026-12-13 0 2\n", name + " 2026-12-13 4 2\n", name + " 2026-12-13 NaN 2\n"):
                self.tree.write(self.tree.path(*parts), content)
                self.unusable("/".join(parts) + ":", ("--holdout",))
            self.tree.write(self.tree.path(*parts), good)
        self.usable(("--holdout",))

    def test_a_misspelled_list_does_not_stand_in_for_the_real_one(self):
        """Alone, without its twin: the list is then missing, which a recorded run does not allow."""
        for kind in (PUBLIC, HOLDOUT):
            path = self.tree.path(*judge.PASSING_FILES[kind])
            other = os.path.join(os.path.dirname(path), "Passing.txt")
            os.rename(path, other)
            self.unusable("differs only in case from PASSING.txt")
            os.rename(other, path)

    def test_hidden_and_other_names_beside_the_lists_are_not_read(self):
        for parts in (("conformance",), ("conformance", "goldens", "_holdout")):
            fifo(self.tree.path(*parts, ".PASSING.txt.swp"))
            fifo(self.tree.path(*parts, "PASSING.txt.orig"))
        self.usable()

    def test_the_directories_of_the_tree_are_real_directories(self):
        for parts in (("conformance",), ("conformance", "goldens"), ("conformance", "goldens", "_holdout")):
            path, label = self.tree.path(*parts), "/".join(parts)
            kept = self.tree.path("kept")
            os.rename(path, kept)
            os.symlink(kept, path)
            with self.subTest(directory=label, entry="a link to it"):
                self.unusable("%s is a symbolic link" % label)
            os.remove(path)
            for entry, make in (("a FIFO", fifo), ("a file", lambda p: self.tree.write(p, "x"))):
                with self.subTest(directory=label, entry=entry):
                    make(path)
                    self.unusable("has no conformance directory" if len(parts) == 1 else "%s is not a directory" % label)
                    remove(path)
            os.rename(kept, path)
        self.usable()

    def test_special_run_modes_validate_layout_before_reading_the_tree(self):
        from test_retract import load_conform

        command = load_conform()
        with tempfile.TemporaryDirectory() as root:
            conformance = os.path.join(root, "conformance")
            os.symlink(os.path.join(root, "missing"), conformance)
            modes = (["--alone", os.path.join(conformance, "alone.txt")],
                     ["--changed", "M", "--smoke", os.path.join(conformance, "smoke.txt")],
                     ["--same-as-serial"])
            for args in modes:
                with self.subTest(args=args), redirect_stderr(io.StringIO()) as errors, \
                        patch.object(command, "HERE", os.path.join(root, "tools")), \
                        patch.object(command, "read_target_areas", side_effect=AssertionError("read before layout check")):
                    self.assertEqual(command.main(args), 2)
                self.assertIn("conformance is a symbolic link", errors.getvalue())

    def test_a_dangling_link_for_the_conformance_directory(self):
        with tempfile.TemporaryDirectory() as root:
            os.symlink(os.path.join(root, "nothing"), os.path.join(root, "conformance"))
            tree = Tree.__new__(Tree)
            tree.root = root
            for args in ALL_MODES:
                code, out = run(tree, *args)
                self.assertEqual(code, 2, out)
                self.assertIn("conformance is a symbolic link", out)


if __name__ == "__main__":
    unittest.main()
