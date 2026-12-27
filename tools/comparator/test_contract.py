# SPDX-License-Identifier: Apache-2.0
"""The comparator against the documents it shares its formats and conventions with
(.claude/agents/nashi-implementer.md R51): tools/comparator/README.md, which ProbeKit, tools/gen-registry,
the oracle run, and tools/readme-status cite, and PROMPT.md §7.3 behind it.

Every test takes a statement from the text of the document and holds the real path of the
comparator to it. Nothing here asks another tool what it does."""
import json
import os
import re
import sys
import unittest
from decimal import Decimal

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import compare  # noqa: E402
import judge  # noqa: E402
from test_conform import Case, Tree  # noqa: E402

PUBLIC, HOLDOUT = judge.PUBLIC, judge.HOLDOUT
ROOT = os.path.dirname(os.path.dirname(HERE))
EXAMPLE = "Combine/Operators/map_basic"


def read(*parts):
    with open(os.path.join(ROOT, *parts), encoding="utf-8") as f:
        return f.read()


def flat(text):
    return " ".join(text.split())


def section(text, heading):
    """The text of one section of the README, down to the next heading of the same or a higher level."""
    level = len(heading) - len(heading.lstrip("#"))
    lines = text.split("\n")
    start = lines.index(heading)
    end = next((i for i in range(start + 1, len(lines)) if re.match(r"#{1,%d} " % level, lines[i])), len(lines))
    return "\n".join(lines[start + 1:end])


def rows(text):
    """The rows of the first table of a section, without the header, as lists of cells."""
    table = [line for line in text.split("\n") if line.startswith("|")]
    return [[cell.strip() for cell in line.strip("|").split("|")] for line in table[2:]]


def json_blocks(text):
    return re.findall(r"```json\n(.*?)```", text, re.S)


class Contract(Case):
    @classmethod
    def setUpClass(cls):
        cls.readme = read("tools", "comparator", "README.md")
        cls.prompt = flat(read("PROMPT.md"))

    def stated(self, sentence, text=None):
        self.assertIn(sentence, flat(self.readme if text is None else text))

    def example(self):
        (block,) = json_blocks(section(self.readme, "## Documents"))
        return block


class Versions(Contract):
    def test_every_convention_has_the_number_the_code_carries(self):
        table = {row[0]: row[2] for row in rows(section(self.readme, "## Versions"))}
        self.assertEqual(table, {"Result document": "`schema` %d" % compare.SCHEMA,
                                 "Probe files and lists": "`layout` %d" % judge.LAYOUT_VERSION,
                                 "Counts": "`status` %d" % judge.STATUS_VERSION})

    def test_every_section_a_version_covers_exists(self):
        headings = {line.lstrip("#").strip() for line in self.readme.split("\n") if line.startswith("#")}
        for row in rows(section(self.readme, "## Versions")):
            for name in re.findall(r'"([^"]+)"', row[1]):
                self.assertIn(name, headings)

    def test_the_schema_of_the_example_is_the_version_and_no_other_is_accepted(self):
        document = compare.loads(self.example())
        self.assertEqual(document["schema"], compare.SCHEMA)
        self.stated("`schema` must be `%d` in both documents" % compare.SCHEMA)
        self.tree.probe("M/A/p")
        for path in (self.tree.golden_path("M/A/p"), self.tree.result_path("M/A/p")):
            for other in (compare.SCHEMA + 1, compare.SCHEMA - 1, str(compare.SCHEMA), float(compare.SCHEMA), None):
                self.tree.edit(path, schema=other)
                self.assertEqual(self.result("M/A/p")[0], "FAIL", other)
            self.tree.edit(path, schema=compare.SCHEMA)
            self.assertEqual(self.result("M/A/p")[0], "PASS")


class WhereThingsAre(Contract):
    def table(self):
        return {row[0]: row[1] for row in rows(section(self.readme, "## Where things are"))}

    def test_the_paths_of_the_table_are_where_the_judge_looks(self):
        table = self.table()
        self.assertEqual(table["Public probe `<id>` = `<Module>/<Area>/<name>`"], "`conformance/probes/<id>.swift`")
        self.assertEqual(table["Holdout probe"], "`conformance/holdout/<id>.swift`")
        self.assertEqual(table["Golden"], "`conformance/goldens/<id>.json`, holdout `conformance/goldens/_holdout/<id>.json`")
        self.assertTrue(table["Linux result"].startswith("`<results>/<id>.json`, holdout `<results>/_holdout/<id>.json`; `<results>` is "
                                                         "`.build/conform/results` or `--results`"))
        self.assertTrue(table["Quarantine"].startswith("`conformance/quarantine.txt`, holdout `conformance/goldens/_holdout/quarantine.txt`:"))
        self.assertTrue(table["Passing probes"].startswith("`conformance/PASSING.txt`, holdout `conformance/goldens/_holdout/PASSING.txt`:"))
        self.assertTrue(table["Varying probes"].startswith(
            "`conformance/VARYING.txt`, holdout `conformance/goldens/_holdout/VARYING.txt`:"))
        self.assertEqual(table["Counts"], "`conformance/STATUS.json`")
        # A tree laid out by those paths, written here letter by letter, and judged.
        root = self.tree.root
        document = json.loads(self.example())
        layout = {"conformance/probes/Combine/Operators/map_basic.swift": "conformance/goldens/Combine/Operators/map_basic.json",
                  "conformance/holdout/Combine/Operators/held.swift": "conformance/goldens/_holdout/Combine/Operators/held.json"}
        results = {"conformance/probes/Combine/Operators/map_basic.swift": ".build/conform/results/Combine/Operators/map_basic.json",
                   "conformance/holdout/Combine/Operators/held.swift": ".build/conform/results/_holdout/Combine/Operators/held.json"}
        for source, golden in layout.items():
            self.tree.write(os.path.join(root, source), "// %s\n" % source)
            probe_id = "Combine/Operators/" + os.path.basename(source)[:-len(".swift")]
            kind = HOLDOUT if "/holdout/" in source else PUBLIC
            for path in (golden, results[source]):
                self.tree.write(os.path.join(root, path), json.dumps(dict(document, probe=probe_id, source_sha256=self.tree.digest(probe_id, kind))))
        code, out = self.tree.conform("--holdout")
        self.assertEqual(code, 0, out)
        self.assertIn("Combine/Operators: public 1/1 PASS; holdout 1/1 PASS", out)
        self.assertEqual(self.tree.read("conformance", "PASSING.txt"), "Combine/Operators/map_basic\n")
        self.assertEqual(self.tree.read("conformance", "goldens", "_holdout", "PASSING.txt"), "Combine/Operators/held\n")
        self.assertTrue(os.path.isfile(os.path.join(root, "conformance", "STATUS.json")))
        # --results names another <results>, laid out the same way.
        other = os.path.join(root, "other")
        os.rename(os.path.join(root, ".build", "conform", "results"), other)
        self.assertEqual(self.tree.conform("--holdout", "--no-write")[0], 1)
        self.assertEqual(self.tree.conform("--holdout", "--results", other)[0], 0)
        self.tree.write(os.path.join(root, "conformance", "quarantine.txt"), "Combine/Operators/map_basic\n")
        code, out = self.tree.conform("--holdout", "--no-write")
        self.assertIn("1 QUARANTINED", out)
        self.tree.write(os.path.join(root, "conformance", "goldens", "_holdout", "quarantine.txt"), "Combine/Operators/held\n")
        code, out = self.tree.conform("--holdout", "--no-write")
        self.assertIn("2 QUARANTINED", out)

    def test_the_line_format_of_a_list(self):
        table = self.table()
        self.assertEqual(table["Quarantine"], "`conformance/quarantine.txt`, holdout `conformance/goldens/_holdout/quarantine.txt`: one probe id "
                                              "as the first word of a line, anything after it is a note; `#` starts a comment")
        self.assertTrue(table["Passing probes"].endswith(": sorted ids, same format"))
        self.tree.probe("M/A/p", actual=2)
        self.tree.probe("M/A/q", actual=2)
        self.tree.probe("M/A/r", actual=2)
        text = "# a comment\n\nM/A/p\n   M/A/q a note M/A/r\n#M/A/r\n\tM/A/zz # M/A/r\n"
        self.tree.write(self.tree.path("conformance", "quarantine.txt"), text)
        self.assertEqual(self.tree.results_by_id(), {"M/A/p": "QUARANTINED", "M/A/q": "QUARANTINED", "M/A/r": "FAIL"})
        os.remove(self.tree.path("conformance", "quarantine.txt"))
        self.tree.write(self.tree.path("conformance", "goldens", "_holdout", "quarantine.txt"), text)
        self.assertEqual(self.tree.results_by_id(), {"M/A/p": "QUARANTINED", "M/A/q": "QUARANTINED", "M/A/r": "FAIL"})
        os.remove(self.tree.path("conformance", "goldens", "_holdout", "quarantine.txt"))
        self.tree.write(self.tree.path("conformance", "PASSING.txt"), text)
        report = judge.run(self.tree.root, mode="ratchet", write=False)
        self.assertEqual(sorted(v["id"] for v in report.ratchet), ["M/A/p", "M/A/q", "M/A/zz"])
        # What the comparator writes is sorted ids, one to a line.
        os.remove(self.tree.path("conformance", "PASSING.txt"))
        for name in ("b", "a", "c"):
            self.tree.probe("M/A/" + name)
        self.tree.conform()
        self.assertEqual(self.tree.read("conformance", "PASSING.txt"), "M/A/a\nM/A/b\nM/A/c\n")

    def test_what_an_id_is(self):
        self.stated("An id has exactly three components of letters, digits, and `_` (ASCII only; a module and an area start with a letter) "
                    "and belongs to one set only.")
        for good in ("Combine/Operators/map_basic", "M/A/p", "M1/A_/_", "m/a/9"):
            self.assertTrue(judge.PROBE_ID.match(good), good)
        for bad in ("M/A", "M/A/p/q", "M/A/", "/A/p", "M//p", "1M/A/p", "M/1A/p", "_M/A/p", "M/_A/p", "M/A/p-q", "M/A/p.q", "M/A/p ", "M/A/p\n",
                    "M\n/A/p", "Mé/A/p", "M/A/é", "M/A/p١", "M/A/p.swift", "../A/p"):
            self.assertFalse(judge.PROBE_ID.match(bad), repr(bad))
            # As the first word of a line of a list, unless the line's first word is another id.
            if bad.split()[0] == bad:
                self.tree.write(self.tree.path("conformance", "PASSING.txt"), bad + "\n")
                self.assertEqual(self.tree.conform("--ratchet")[0], 2, repr(bad))

    def test_no_file_over_the_stated_size_is_read(self):
        self.stated("No file larger than 16 MiB is read; such a document is unreadable, such a list is an error, and such a probe source "
                    "fails its probe.")
        self.assertEqual(judge.MAX_FILE_BYTES, 16 * 1024 * 1024)
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q")
        with open(self.tree.source("M/A/p"), "ab") as f:
            f.truncate(judge.MAX_FILE_BYTES + 1)
        self.assertEqual(self.result("M/A/p"), ("FAIL", ["the probe source cannot be read: it is larger than %d bytes" % judge.MAX_FILE_BYTES]))
        self.assertEqual(self.result("M/A/q"), ("PASS", []))
        with open(self.tree.path("conformance", "quarantine.txt"), "wb") as f:
            f.write(b"M/A/p\n")
            f.truncate(judge.MAX_FILE_BYTES + 1)
        code, out = self.tree.conform()
        self.assertEqual(code, 2, out)
        self.assertIn("conformance/quarantine.txt cannot be read: it is larger than", out)
        with open(self.tree.path("conformance", "quarantine.txt"), "wb") as f:
            f.write(b"M/A/p\n")
            f.truncate(judge.MAX_FILE_BYTES)
        self.assertEqual(self.tree.conform("--no-write")[0], 2)  # NUL bytes are not an id; the size itself is read

    def test_the_fixed_names_are_those_the_document_lists(self):
        self.stated("from a name the comparator reads there (`probes`, `holdout`, `goldens`, `quarantine.txt`, `PASSING.txt`, `STATUS.json`, `VARYING.txt`, `OPTIONAL_LIBRARIES.txt`; "
                    "`_holdout`; the holdout's `PASSING.txt`, `quarantine.txt` and `VARYING.txt`)")
        self.assertEqual(judge.FIXED_NAMES, {("conformance",): ("probes", "holdout", "goldens", "quarantine.txt", "PASSING.txt", "STATUS.json", "VARYING.txt", "OPTIONAL_LIBRARIES.txt"),
                                             ("conformance", "goldens"): ("_holdout",),
                                             ("conformance", "goldens", "_holdout"): ("PASSING.txt", "quarantine.txt", "VARYING.txt")})

    def test_the_outcomes_of_entries_that_are_not_regular_files_are_the_table(self):
        """The table itself; test_entries.py drives each row."""
        table = dict(rows(section(self.readme, "## Entries that are not regular files")))
        self.assertEqual(set(table.values()), {"the tree cannot be judged, exit code 2",
                                               "that probe is `FAIL` (not `NO_GOLDEN`: something is there, and it is not a golden)",
                                               "that probe is `FAIL`",
                                               "the tree cannot be judged, exit code 2, and nothing is written through it"})
        self.assertEqual(len(table), 4)

    def test_another_spelling_of_a_documents_path_fails_its_probe(self):
        self.stated("A name that differs only in letter case from the file name of a golden or a result, or from a directory on the way to it "
                    "below `conformance/goldens` or the results directory (`<name>.JSON`, `<NAME>.json`, `conformance/goldens/<module>`, "
                    "`<results>/_Holdout`), is such an entry whatever kind it is and whether or not the exact name is there too: it is never "
                    "opened, and every probe whose golden or result is looked up through that name is `FAIL`, not `NO_GOLDEN` and not `PASS`.")
        self.stated("A name that differs from a name on that path only in letter case is not passed over")
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/h", judge.HOLDOUT)
        self.assertEqual(self.tree.conform("--holdout", "--no-write")[0], 0)
        public, holdout = judge.PUBLIC, judge.HOLDOUT
        ways = [(self.tree.golden_path("M/A/p"), "P.json", public), (self.tree.golden_path("M/A/p"), "p.JSON", public),
                (self.tree.result_path("M/A/p"), "P.json", public), (self.tree.path("conformance", "goldens", "M"), "m", public),
                (os.path.join(self.tree.results, "_holdout"), "_Holdout", holdout)]
        for path, spelling, failing in ways:
            other = os.path.join(os.path.dirname(path), spelling)
            for make, undo in ((lambda: os.mkdir(other), lambda: os.rmdir(other)), (lambda: os.rename(path, other), lambda: os.rename(other, path))):
                make()
                report = judge.run(self.tree.root, holdout=True, write=False)
                self.assertEqual({entry["set"]: entry["result"] for entry in report.entries},
                                 {kind: "FAIL" if kind == failing else "PASS" for kind in (public, holdout)}, (path, spelling))
                undo()
        self.assertTrue(judge.run(self.tree.root, holdout=True, write=False).ok())


class Documents(Contract):
    def judged(self, golden, actual=None, probe_id=EXAMPLE):
        """The verdict on a probe whose golden and result are the given documents, each given the
        hash of the source, which the example leaves as a placeholder."""
        self.tree.write(self.tree.source(probe_id), "// source\n")
        digest = self.tree.digest(probe_id)
        for path, document in ((self.tree.golden_path(probe_id), golden), (self.tree.result_path(probe_id), golden if actual is None else actual)):
            document = dict(document)
            if document.get("source_sha256") == "0" * 64:
                document["source_sha256"] = digest
            self.tree.write(path, json.dumps(document))
        return self.result(probe_id)

    def test_the_example_document_is_judged_as_the_text_says(self):
        example = json.loads(self.example())
        self.assertEqual(example["probe"], EXAMPLE)
        self.assertEqual(self.judged(example), ("PASS", []))
        # Another version of the source: the golden is NO_GOLDEN, the result FAIL.
        self.stated("A golden of another version of the source is `NO_GOLDEN` (it needs an oracle run); a result of another version is `FAIL`; "
                    "a document without the field is malformed.")
        self.assertEqual(self.judged(dict(example, source_sha256="1" * 64), example)[0], "NO_GOLDEN")
        self.assertEqual(self.judged(example, dict(example, source_sha256="1" * 64))[0], "FAIL")
        without = {k: v for k, v in example.items() if k != "source_sha256"}
        self.assertEqual(self.judged(without, example)[0], "FAIL")
        self.assertEqual(self.judged(example, without)[0], "FAIL")
        for malformed in ("0" * 63, "A" * 64, "g" * 64, " " + "0" * 64):
            self.assertEqual(self.judged(dict(example, source_sha256=malformed), example)[0], "FAIL", malformed)
        # `probe` must be the probe's id.
        self.assertEqual(self.judged(dict(example, probe="Combine/Operators/other"), example)[0], "FAIL")
        self.assertEqual(self.judged(example, dict(example, probe="Combine/Operators/other"))[0], "FAIL")
        # Other top-level fields are ignored.
        self.stated("Other top-level fields (`screenshots`) are ignored.")
        self.assertEqual(self.judged(example, dict(example, screenshots=["a"], extra=1))[0], "PASS")
        # Records are compared in order; a key is recorded once; a golden without records is malformed.
        reordered = dict(example, records=example["records"][::-1])
        self.assertEqual(self.judged(example, reordered)[0], "FAIL")
        self.assertEqual(self.judged(dict(example, records=example["records"] * 2))[0], "FAIL")
        self.assertEqual(self.judged(dict(example, records=[]))[0], "FAIL")

    def test_the_status_members_the_host_adds(self):
        self.stated('`"status"`: absent or `"ok"` for a run that finished; `"trap"` with `"trap": "<API name>"`')
        example = json.loads(self.example())
        self.assertEqual(self.judged(example, dict(example, status="ok"))[0], "PASS")
        self.assertEqual(self.judged(example, dict(example, status="trap", trap="UIView.layoutSubviews()", records=[]))[0], "TRAP")
        self.assertEqual(self.judged(example, dict(example, status="trap"))[0], "FAIL")
        self.assertEqual(self.judged(example, dict(example, status="crash"))[0], "FAIL")
        self.assertEqual(self.judged(example, dict(example, status="timeout"))[0], "FAIL")
        self.assertEqual(self.judged(dict(example, status="trap", trap="X.y"), example)[0], "FAIL")
        self.assertEqual(self.judged(dict(example, status="ok"), example)[0], "PASS")

    def test_the_kinds_of_the_table_are_the_kinds_compared(self):
        table = rows(section(self.readme, "### Record kinds"))
        self.assertEqual(tuple(row[0].strip("`") for row in table), compare.KINDS)
        self.stated("It must be the same on both sides, an unknown kind never passes, and a missing kind is `value`.")
        example = json.loads(self.example())
        values = {"value": [1, "a"], "geometry": [0.0, 1.0], "color": [0.5, 0.5, 0.5, 1.0], "sample": [0.5, 0.5, 0.5, 1.0],
                  "text": {"lines": [{"range": [0, 2], "width": 10.0, "height": 12.0}], "width": 10.0, "height": 12.0},
                  "snapshot": {"class": "UIView", "frame": [0.0, 0.0, 1.0, 1.0]}}
        self.assertEqual(set(values), set(compare.KINDS))
        for kind, value in values.items():
            document = dict(example, records=[{"key": "k", "kind": kind, "value": value}])
            self.assertEqual(self.judged(document), ("PASS", []), kind)
            for other in compare.KINDS:
                if other != kind and not (kind in ("text", "snapshot") or other in ("text", "snapshot")):
                    self.assertEqual(self.judged(document, dict(example, records=[{"key": "k", "kind": other, "value": value}]))[0], "FAIL", (kind, other))
        unknown = dict(example, records=[{"key": "k", "kind": "pixels", "value": 1}])
        self.assertEqual(self.judged(unknown)[0], "FAIL")
        missing = dict(example, records=[{"key": "k", "value": 1}])
        self.assertEqual(self.judged(missing, dict(example, records=[{"key": "k", "kind": "value", "value": 1}]))[0], "PASS")
        self.assertEqual(self.judged(missing, dict(example, records=[{"key": "k", "kind": "color", "value": 1}]))[0], "FAIL")

    def test_the_limits_of_the_table_are_those_of_prompt_7_3(self):
        for row in ("| Integers, strings, booleans, structure, class names | Exact match |",
                    "| Floating point (general) | Absolute error or relative error of 1e-6 or less |",
                    "| frame, bounds, position | Difference in each component of 1 pixel (1/scale pt) or less |",
                    "| RGBA values of colors | Difference in each component of 1/255 or less |",
                    "| RGBA of sample points (§7.1) | Difference in each component of 2/255 or less |",
                    "differences in width and height of 0.5pt or less |",
                    "size difference in each component no more than the larger of 5% or 2pt |",
                    "Results are `PASS` / `FAIL` / `NO_GOLDEN` / `QUARANTINED` / `TRAP`."):
            self.assertIn(row, self.prompt)
        self.assertEqual(judge.RESULTS, ("PASS", "FAIL", "NO_GOLDEN", "QUARANTINED", "TRAP"))
        kinds = {row[0].strip("`"): row[2] for row in rows(section(self.readme, "### Record kinds"))}
        self.assertEqual(kinds["value"], "Exact; two floating-point numbers may differ by 1e-6, or by 1e-6 of the golden")
        self.assertEqual(kinds["geometry"], "Every number within one pixel, 1/scale pt")
        self.assertEqual(kinds["color"], "Every number within 1/255")
        self.assertEqual(kinds["sample"], "Every number within 2/255")
        self.assertEqual(compare.FLOAT_TOLERANCE, Decimal("1e-6"))
        for limit, parts in ((compare.COLOR[1], 1), (compare.SAMPLE[1], 2)):
            self.assertLessEqual(limit * 255, parts)
            self.assertGreater(limit * 255, parts - Decimal("1e-20"))
        self.assertEqual(compare.TEXT_SIZE[1], Decimal("0.5"))
        self.assertEqual(compare.SCALES, (1, 2, 3))
        # Each limit on the real path: at the limit, as the 6 decimal places allow, and just past it.
        example = json.loads(self.example())

        def verdict(kind, golden, actual, probe_id=EXAMPLE, **extra):
            documents = [dict(example, probe=probe_id, records=[dict({"key": "k", "kind": kind, "value": value}, **extra)]) for value in (golden, actual)]
            return self.judged(documents[0], documents[1], probe_id)[0]

        cases = (("value", 1.0, 1.000001, 1.000002, {}), ("value", 1000000.0, 1000001.0, 1000001.1, {}),
                 ("geometry", [0.0], [1.0], [1.000001], {"scale": 1}), ("geometry", [0.0], [0.5], [0.500001], {"scale": 2}),
                 ("geometry", [0.0], [0.333333], [0.333334], {"scale": 3}), ("geometry", [0.0], [0.333333], [0.333334], {}),
                 ("color", [0.0], [0.003921], [0.003922], {}), ("sample", [0.0], [0.007843], [0.007844], {}),
                 ("text", {"lines": [], "width": 10.0}, {"lines": [], "width": 10.5}, {"lines": [], "width": 10.500001}, {}),
                 ("snapshot", {"class": "V", "frame": [0.0]}, {"class": "V", "frame": [0.333333]}, {"class": "V", "frame": [0.333334]}, {}),
                 ("snapshot", {"class": "V", "tintColor": [0.0]}, {"class": "V", "tintColor": [0.003921]}, {"class": "V", "tintColor": [0.003922]}, {}))
        for kind, golden, inside, outside, extra in cases:
            self.assertEqual(verdict(kind, golden, inside, **extra), "PASS", (kind, inside))
            self.assertEqual(verdict(kind, golden, outside, **extra), "FAIL", (kind, outside))
        # Under SystemFont/: the larger of 5% and 2 pt, and only there.
        system = "UIKit/SystemFont/label"
        measured = lambda width: {"lines": [{"range": [0, 1], "width": width, "height": 1.0}], "width": width, "height": 1.0}
        self.assertEqual(verdict("text", measured(10.0), measured(12.0), system), "PASS")
        self.assertEqual(verdict("text", measured(10.0), measured(12.000001), system), "FAIL")
        self.assertEqual(verdict("text", measured(100.0), measured(105.0), system), "PASS")
        self.assertEqual(verdict("text", measured(100.0), measured(105.0001), system), "FAIL")
        self.assertEqual(verdict("text", measured(10.0), measured(12.0)), "FAIL")
        self.assertEqual(verdict("text", measured(10.0), {"lines": [], "width": 10.0, "height": 1.0}, system), "FAIL")

    def test_numbers_as_the_text_says(self):
        self.stated("`2` never matches `2.0`")
        self.stated("So does a number spelled with more than 64 characters or with an exponent beyond ±400")
        self.assertEqual((compare.MAX_NUMBER_LENGTH, compare.MAX_EXPONENT), (64, 400))
        example = json.loads(self.example())

        def with_value(text):
            self.tree.write(self.tree.source(EXAMPLE), "// source\n")
            document = dict(example, source_sha256=self.tree.digest(EXAMPLE), records=[{"key": "k", "kind": "value", "value": "@"}])
            return json.dumps(document).replace('"@"', text)

        def verdict(golden, actual):
            self.tree.write(self.tree.golden_path(EXAMPLE), with_value(golden))
            self.tree.write(self.tree.result_path(EXAMPLE), with_value(actual))
            return self.result(EXAMPLE)[0]

        self.assertEqual(verdict("2", "2"), "PASS")
        self.assertEqual(verdict("2", "2.0"), "FAIL")
        self.assertEqual(verdict("2.0", "2"), "FAIL")
        self.assertEqual(verdict('"NaN"', '"NaN"'), "PASS")
        self.assertEqual(verdict('"+Infinity"', '"-Infinity"'), "FAIL")
        for literal in ("NaN", "Infinity", "-Infinity", "1e401", "1e-401", "1." + "0" * 63):
            self.assertEqual(verdict(literal, literal), "FAIL", literal)
        for literal in ("1e400", "1e-400", "1." + "0" * 62):
            self.assertEqual(verdict(literal, literal), "PASS", literal)

    def test_the_results_are_decided_in_the_stated_order(self):
        self.stated("Decided in this order: `QUARANTINED` (listed in either quarantine list); `NO_GOLDEN` (no golden, or one of another version of the "
                    "probe source); `FAIL`")
        self.tree.probe("M/A/p", golden=None, actual=None)
        self.assertEqual(self.result("M/A/p")[0], "NO_GOLDEN")
        self.tree.probe("M/A/p", golden=None, status="trap")
        self.assertEqual(self.result("M/A/p")[0], "NO_GOLDEN")
        self.tree.probe("M/A/p", actual=None)
        self.assertEqual(self.result("M/A/p")[0], "FAIL")
        self.tree.probe("M/A/p", status="trap", actual=2)
        self.assertEqual(self.result("M/A/p")[0], "TRAP")
        self.tree.probe("M/A/p", status="crash")
        self.assertEqual(self.result("M/A/p")[0], "FAIL")
        self.tree.probe("M/A/p")
        self.assertEqual(self.result("M/A/p")[0], "PASS")
        self.tree.quarantine("M/A/p")
        for options in (dict(golden=None, actual=None), dict(actual=2), dict(status="trap"), dict()):
            self.tree.probe("M/A/p", **options)
            self.assertEqual(self.result("M/A/p")[0], "QUARANTINED")


class StatusDocument(Contract):
    def test_a_run_writes_the_example_of_the_text_byte_for_byte_but_for_the_line_breaks(self):
        (block,) = json_blocks(section(self.readme, "## STATUS.json"))
        self.stated("The file is written with one space of indentation, keys sorted, and a final newline.")
        self.stated("After a run with `--holdout` over a tree with one passing public probe and one passing holdout probe in `Combine/Operators`:")
        self.tree.probe("Combine/Operators/map_basic")
        self.tree.probe("Combine/Operators/held", HOLDOUT)
        self.assertEqual(self.tree.conform("--holdout")[0], 0)
        written = self.tree.read("conformance", "STATUS.json")
        self.assertEqual(json.loads(written), json.loads(block))
        self.assertEqual(written, json.dumps(json.loads(block), indent=1, sort_keys=True) + "\n")
        # The members the text names, for a reader that is not the comparator.
        document = json.loads(written)
        counts = sorted(["total"] + [result.lower() for result in judge.RESULTS])
        self.assertEqual(sorted(document), ["holdout_total", "modules", "total"])
        self.assertEqual(sorted(document["total"]), counts)
        self.assertEqual(sorted(document["holdout_total"]), counts)
        self.assertEqual(sorted(document["modules"]["Combine"]), sorted(counts + ["areas", "holdout"]))
        self.assertEqual(sorted(document["modules"]["Combine"]["areas"]["Operators"]), ["holdout", "public"])

    def test_an_area_judged_on_the_build_for_the_target_has_the_member_the_text_names_and_no_other_does(self):
        text = section(self.readme, "## STATUS.json")
        self.stated("An area whose counts were obtained on the build for the Nashi target", text)
        self.stated('has, beside its sets, the member `"build": "target"`.', text)
        self.stated("An area whose counts were obtained on the official toolchain's build has no such member, and that is the only way it is written: "
                    '`"build"` with any other value is not what the comparator writes.', text)
        self.stated("No module and no total has the member; their counts add up areas of both builds.", text)
        self.stated('"Operators": {"build": "target", "holdout": {...}, "public": {...}}', text)
        (block,) = json_blocks(text)
        self.tree.probe("Combine/Operators/map_basic")
        self.tree.probe("Combine/Operators/held", HOLDOUT)
        self.tree.probe("Combine/Subjects/send")
        judge.run(self.tree.root, holdout=True, target_areas=["Combine/Operators"])
        written = self.tree.status()
        example = json.loads(block)["modules"]["Combine"]["areas"]["Operators"]
        self.assertEqual(written["modules"]["Combine"]["areas"], {"Operators": dict(example, build="target"), "Subjects": {"public": example["public"]}})
        self.assertEqual(self.tree.read("conformance", "STATUS.json"), json.dumps(written, indent=1, sort_keys=True) + "\n")
        self.assertEqual((written["total"]["total"], written["modules"]["Combine"]["total"], written["holdout_total"]["total"]), (2, 2, 1))
        self.assertNotIn("build", list(written) + list(written["modules"]["Combine"]))
        # The file is the record of a run, and the same member with another value is not.
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)
        good = self.tree.read("conformance", "STATUS.json")
        for other in ('"build": "toolchain"', '"build": "nashi"', '"build": null', '"build": true'):
            self.tree.write(self.tree.path("conformance", "STATUS.json"), good.replace('"build": "target"', other))
            self.assertEqual(self.tree.conform("--ratchet")[0], 2, other)

    def test_a_run_sets_the_mark_for_the_areas_it_judged_in_full_on_the_target_and_keeps_it_otherwise(self):
        text = section(self.readme, "## STATUS.json")
        self.stated("A run that writes sets the mark for exactly the areas it judged in full whose results the runner of the target wrote in that very "
                    "run, and takes it from every other area it judged in full; an area it did not judge in full (one outside the filter, or under a "
                    "filter that names a probe) keeps its counts and its mark.", text)
        self.stated("A run for which no runner ran (`--root`) has no area of the target, so the areas it judges in full lose the mark", text)
        self.stated("The holdout counts that an area keeps from its last holdout run are dropped when the mark of the area changes", text)
        for area in ("M/A", "M/B"):
            self.tree.probe(area + "/p")
            self.tree.probe(area + "/h", HOLDOUT)
        build = lambda: {name: area.get("build") for name, area in self.tree.status()["modules"]["M"]["areas"].items()}
        judge.run(self.tree.root, holdout=True, target_areas=["M/A", "M/B"])
        self.assertEqual(build(), {"A": "target", "B": "target"})
        judge.run(self.tree.root, holdout=True, prefix="M/B/p")
        judge.run(self.tree.root, holdout=True, prefix="M/A", target_areas=["M/A"])
        self.assertEqual(build(), {"A": "target", "B": "target"})
        self.assertEqual(self.tree.conform("--filter", "M/B")[0], 0)
        self.assertEqual(build(), {"A": "target", "B": None})
        self.assertEqual(sorted(self.tree.status()["modules"]["M"]["areas"]["B"]), ["public"])
        self.assertEqual(self.tree.conform("--holdout")[0], 0)
        self.assertEqual(build(), {"A": None, "B": None})

    def test_the_file_of_the_version_before_is_a_file_of_this_one(self):
        self.stated("`status` 2 adds the member `build` of an area; a file of `status` 1 is the file of `status` 2 in which no area was judged on the "
                    "build for the Nashi target, so no file had to be written again.")
        self.assertEqual(judge.STATUS_VERSION, 2)
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/h", HOLDOUT)
        self.tree.listing(PUBLIC, ["M/A/p"])
        self.tree.listing(HOLDOUT, ["M/A/h"])
        counts = {"fail": 0, "no_golden": 0, "pass": 1, "quarantined": 0, "total": 1, "trap": 0}
        # Written here member by member as the text of `status` 1 had it.
        before = json.dumps({"holdout_total": counts, "total": counts,
                             "modules": {"M": dict(counts, holdout=counts, areas={"A": {"holdout": counts, "public": counts}})}}, indent=1, sort_keys=True) + "\n"
        self.tree.write(self.tree.path("conformance", "STATUS.json"), before)
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)
        self.assertEqual(self.tree.conform("--holdout")[0], 0)
        self.assertEqual(self.tree.read("conformance", "STATUS.json"), before)

    def test_a_set_without_probes_in_an_area_has_no_member(self):
        self.stated("an area has `public`, `holdout`, or both, and a set without probes in an area has no member")
        self.tree.probe("M/A/p")
        self.tree.probe("M/B/h", HOLDOUT)
        self.tree.conform("--holdout")
        areas = self.tree.status()["modules"]["M"]["areas"]
        self.assertEqual((sorted(areas["A"]), sorted(areas["B"])), (["public"], ["holdout"]))

    def test_the_example_is_accepted_as_the_record_of_a_run_and_an_edit_of_it_is_not(self):
        (block,) = json_blocks(section(self.readme, "## STATUS.json"))
        self.tree.probe("Combine/Operators/map_basic")
        self.tree.probe("Combine/Operators/held", HOLDOUT)
        self.tree.listing(PUBLIC, ["Combine/Operators/map_basic"])
        self.tree.listing(HOLDOUT, ["Combine/Operators/held"])
        self.tree.write(self.tree.path("conformance", "STATUS.json"), block)
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)
        self.tree.write(self.tree.path("conformance", "STATUS.json"), block.replace('"modules"', '"version": 1, "modules"'))
        self.assertEqual(self.tree.conform("--ratchet")[0], 2)


class Modes(Contract):
    def test_exit_codes(self):
        self.stated("Exit codes: 0 everything judged passes, 1 something does not, 2 the request or the tree is unusable.")
        self.tree.probe("M/A/p")
        self.assertEqual(self.tree.conform("--no-write")[0], 0)
        self.tree.probe("M/A/q", actual=2)
        self.assertEqual(self.tree.conform("--no-write")[0], 1)
        self.assertEqual(self.tree.conform("--no-write", "--filter", "M/A/p/q")[0], 2)
        self.tree.write(self.tree.path("conformance", "quarantine.txt"), "nonsense\n")
        self.assertEqual(self.tree.conform("--no-write")[0], 2)

    def test_filtered_public_json_verdict(self):
        heading = "### Filtered public JSON verdict, version 1"
        self.stated("`tools/conform --no-write --json --filter <Module>/<Area>/<name>`",
                    section(self.readme, heading))
        self.tree.probe("M/A/other", actual=2)
        self.tree.probe("M/A/private", HOLDOUT, actual=2)
        for result, actual, status, code in (("PASS", 1, "ok", 0), ("FAIL", 2, "ok", 1),
                                             ("TRAP", 1, "trap", 1)):
            with self.subTest(result=result):
                self.tree.probe("M/A/p", actual=actual, status=status)
                before = self.tree.files()
                exit_code, report = self.tree.json("--no-write", "--filter", "M/A/p")
                self.assertEqual(exit_code, code)
                self.assertEqual(report["mode"], "plain")
                self.assertIs(report["ok"], code == 0)
                self.assertEqual([(entry["id"], entry["result"]) for entry in report["probes"]],
                                 [("M/A/p", result)])
                self.assertEqual(self.tree.files(), before)

    def test_the_gate_is_that_of_prompt_4_2_and_7_4(self):
        self.stated("**`--gate --holdout --filter <Module>/<Area>`** (PROMPT.md §4.2, §7.4)")
        self.assertEqual(judge.OVERFIT_POINTS, 10)
        gate = ("--gate", "--holdout", "--filter", "M/A")
        self.tree.probe("M/A/p")
        self.assertEqual(self.tree.conform(*gate)[0], 1)               # no holdout probe
        self.tree.probe("M/A/h", HOLDOUT)
        self.assertEqual(self.tree.conform(*gate)[0], 0)
        os.remove(self.tree.source("M/A/p"))
        self.assertEqual(self.tree.conform(*gate)[0], 1)               # no public probe
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q", actual=2)
        self.assertEqual(self.tree.conform(*gate)[0], 1)               # a probe that does not pass
        self.tree.quarantine("M/A/q")
        self.assertEqual(self.tree.conform(*gate)[0], 0)               # unless it is quarantined
        self.tree.probe("N/B/listed", actual=2)
        self.assertEqual(self.tree.conform(*gate)[0], 0)
        self.tree.listing(PUBLIC, ["N/B/listed"])
        self.assertEqual(self.tree.conform(*gate)[0], 1)               # the ratchet, anywhere
        self.assertEqual(self.tree.conform("--gate", "--filter", "M/A")[0], 2)
        self.assertEqual(self.tree.conform("--gate", "--holdout")[0], 2)


if __name__ == "__main__":
    unittest.main()
