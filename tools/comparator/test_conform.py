# SPDX-License-Identifier: Apache-2.0
"""Tests of the judge: the five results, the filter, the holdout, STATUS.json, the lists of passing
probes, the ratchet, and the merge gate. Each test builds a small conformance tree in a temporary
directory and judges it, mostly through the tools/conform command line."""
from contextlib import redirect_stdout
import hashlib
import io
import json
import os
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest
import unittest.mock
from types import SimpleNamespace

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "harness"))
from hang_limit import HANG_LIMIT

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import judge  # noqa: E402

CONFORM = os.path.join(os.path.dirname(HERE), "conform")
PUBLIC, HOLDOUT = judge.PUBLIC, judge.HOLDOUT
SECRET = "holdout_only_name"
GATE = ("--gate", "--holdout", "--filter", "M/A")
ALL_MODES = ((), ("--holdout",), ("--no-write",), ("--filter", "M/A"), ("--ratchet",), GATE)
ZERO = {"total": 0, "pass": 0, "fail": 0, "no_golden": 0, "quarantined": 0, "trap": 0}


def records(value=1):
    return [{"key": "v", "kind": "value", "value": value}]


class Tree:
    def __init__(self, root):
        self.root = root
        self.results = os.path.join(root, *judge.DEFAULT_RESULTS)
        for kind in (PUBLIC, HOLDOUT):
            os.makedirs(self.path(*judge.PROBE_DIRS[kind]))

    def path(self, *parts):
        return os.path.join(self.root, *parts)

    def write(self, path, text):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)

    def read(self, *parts):
        with open(self.path(*parts)) as f:
            return f.read()

    def source(self, probe_id, kind=PUBLIC):
        return self.path(*judge.PROBE_DIRS[kind], probe_id + ".swift")

    def golden_path(self, probe_id, kind=PUBLIC):
        return self.path(*judge.GOLDEN_DIRS[kind], probe_id + ".json")

    def result_path(self, probe_id, kind=PUBLIC):
        return os.path.join(self.results, *judge.RESULT_DIRS[kind], probe_id + ".json")

    def probe(self, probe_id, kind=PUBLIC, golden=1, actual=1, status="ok", **result_fields):
        """A probe whose golden records `golden` and whose Linux run recorded `actual`.
        golden=None leaves out the golden; actual=None leaves out the Linux result."""
        self.write(self.source(probe_id, kind), "// probe %s\n" % probe_id)
        if status == "trap":
            result_fields.setdefault("trap", "UIView.layoutSubviews()")
        for path in (self.golden_path(probe_id, kind), self.result_path(probe_id, kind)):
            if os.path.exists(path):
                os.remove(path)
        if golden is not None:
            self.document(self.golden_path(probe_id, kind), probe_id, kind, records=records(golden))
        if actual is not None:
            self.document(self.result_path(probe_id, kind), probe_id, kind, status=status, records=records(actual), **result_fields)

    def document(self, path, probe_id, kind=PUBLIC, **fields):
        """Write a golden or a result as its writers do; a field given as None is left out."""
        document = {"probe": probe_id, "schema": 1, "source_sha256": self.digest(probe_id, kind)}
        document.update(fields)
        self.write(path, json.dumps({k: v for k, v in document.items() if v is not None}))

    def edit(self, path, remove=(), **fields):
        """Change fields of a document that exists, and remove those named in `remove`."""
        with open(path) as f:
            document = json.load(f)
        document.update(fields)
        self.write(path, json.dumps({k: v for k, v in document.items() if k not in remove}))

    def digest(self, probe_id, kind=PUBLIC):
        with open(self.source(probe_id, kind), "rb") as f:
            return hashlib.sha256(f.read()).hexdigest()

    def listing(self, kind, ids):
        self.write(self.path(*judge.PASSING_FILES[kind]), "".join(i + "\n" for i in ids))

    def listed(self, kind=PUBLIC):
        path = self.path(*judge.PASSING_FILES[kind])
        return self.read(*judge.PASSING_FILES[kind]).split() if os.path.exists(path) else None

    def quarantine(self, *ids):
        self.write(self.path("conformance", "quarantine.txt"), "".join(i + "\n" for i in ids))

    def status(self):
        return json.loads(self.read("conformance", "STATUS.json"))

    def status_after_run(self, *args):
        self.conform(*args)
        return self.status()

    def files(self):
        found = {}
        for directory, _, names in os.walk(self.root):
            for name in names:
                path = os.path.join(directory, name)
                with open(path, "rb") as f:
                    found[os.path.relpath(path, self.root)] = f.read()
        return found

    def conform(self, *args):
        proc = subprocess.run([sys.executable, "-B", CONFORM, "--root", self.root] + list(args), text=True, capture_output=True)
        if "Traceback" in proc.stderr:
            raise AssertionError("tools/conform crashed:\n" + proc.stderr)
        return proc.returncode, proc.stdout + proc.stderr

    def json(self, *args):
        code, out = self.conform("--json", *args)
        return code, json.loads(out)

    def results_by_id(self, *args, **options):
        report = judge.run(self.root, write=False, **options)
        return {e["id"]: e["result"] for e in report.entries}


class Case(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.tree = Tree(self.directory.name)

    def result(self, probe_id, kind=PUBLIC):
        report = judge.run(self.tree.root, holdout=kind == HOLDOUT, write=False)
        entry = [e for e in report.entries if e["id"] == probe_id and e["set"] == kind]
        self.assertEqual(len(entry), 1)
        return entry[0]["result"], entry[0]["details"]

    def unusable(self, expect, *modes, tree=None):
        """Every mode given (all of them by default) stops with exit code 2 and says why."""
        for args in modes or ALL_MODES:
            code, out = (tree or self.tree).conform(*args)
            self.assertEqual(code, 2, (args, out))
            self.assertIn(expect, out, args)
            self.assertNotIn(SECRET, out, args)


class FiveResults(Case):
    def test_pass(self):
        self.tree.probe("M/A/p")
        self.assertEqual(self.result("M/A/p"), ("PASS", []))

    def test_fail_on_a_difference(self):
        self.tree.probe("M/A/p", golden=1, actual=2)
        result, details = self.result("M/A/p")
        self.assertEqual(result, "FAIL")
        self.assertIn("expected 1, got 2", details[0])

    def test_a_number_out_of_range_fails_that_probe_only(self):
        # Short strings only: the comparator must refuse them before computing anything.
        cases = (("1e401", "1e401", "cannot be read"), ("1.0", "1e99999999999999999999", "cannot be read"),
                 ("1e99999999999999999999", "1.0", "cannot be read"), ("1.0", "9" * 65, "cannot be read"), ("1e400", "3e400", "expected"))
        for golden, actual, expected in cases:
            self.tree.probe("M/A/bad")
            self.tree.probe("M/A/good")
            document = '{"probe": "M/A/bad", "schema": 1, "source_sha256": "%s", "records": [{"key": "v", "kind": "value", "value": %%s}]}' % self.tree.digest("M/A/bad")
            self.tree.write(self.tree.golden_path("M/A/bad"), document % golden)
            self.tree.write(self.tree.result_path("M/A/bad"), document % actual)
            result, details = self.result("M/A/bad")
            self.assertEqual(result, "FAIL")
            self.assertIn(expected, details[0])
            self.assertEqual(self.result("M/A/good")[0], "PASS")
            code, out = self.tree.conform()
            self.assertEqual(code, 1, out)
            self.assertIn("FAIL M/A/bad", out)
            self.assertEqual(self.tree.listed(), ["M/A/good"])
            self.assertEqual(self.tree.status()["total"], dict(ZERO, total=2, **{"pass": 1}, fail=1))
            self.tree.listing(PUBLIC, ["M/A/bad", "M/A/good"])
            code, out = self.tree.conform("--ratchet")
            self.assertEqual(code, 1, out)
            self.assertIn("RATCHET M/A/bad", out)
            self.assertNotIn("RATCHET M/A/good", out)
            os.remove(self.tree.path(*judge.PASSING_FILES[PUBLIC]))
            os.remove(self.tree.path(*judge.STATUS_FILE))

    def test_a_document_too_large_to_read_fails_that_probe_only(self):
        self.tree.probe("M/A/big", golden="x" * 600, actual="x" * 600)
        self.tree.probe("M/A/small")
        self.assertEqual(self.tree.results_by_id(), {"M/A/big": "PASS", "M/A/small": "PASS"})
        original = judge.MAX_FILE_BYTES
        judge.MAX_FILE_BYTES = 500
        try:
            self.assertEqual(self.tree.results_by_id(), {"M/A/big": "FAIL", "M/A/small": "PASS"})
            self.assertIn("larger than 500 bytes", self.result("M/A/big")[1][0])
            self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "# %s\n" % ("x" * 600))
            with self.assertRaises(judge.ConformError):
                self.tree.results_by_id()
        finally:
            judge.MAX_FILE_BYTES = original

    def test_no_golden(self):
        self.tree.probe("M/A/p", golden=None)
        self.assertEqual(self.result("M/A/p"), ("NO_GOLDEN", []))

    def test_no_golden_still_displays_a_current_build_diagnostic(self):
        diagnostic = "conformance/probes/M/A/p.swift:42:17: error: value of type 'LongTypeName' has no member 'missingMember'"
        self.tree.probe("M/A/p", golden=None, status="build_error", detail=diagnostic)
        result, details = self.result("M/A/p")
        self.assertEqual(result, "NO_GOLDEN")
        self.assertEqual(details, ['the probe did not finish on Linux: status "build_error"\n' + diagnostic])

    def test_a_build_error_without_a_diagnostic_is_malformed(self):
        self.tree.probe("M/A/p", status="build_error")
        self.assertEqual(self.result("M/A/p"), ("FAIL", ["malformed Linux result: a build error must record its diagnostic in detail"]))

    def test_no_golden_even_if_the_probe_traps_or_has_no_result(self):
        self.tree.probe("M/A/p", golden=None, status="trap")
        self.tree.probe("M/A/q", golden=None, actual=None)
        self.assertEqual(self.tree.results_by_id(), {"M/A/p": "NO_GOLDEN", "M/A/q": "NO_GOLDEN"})

    def test_trap(self):
        self.tree.probe("M/A/p", status="trap", trap="UIView.layoutSubviews()")
        result, details = self.result("M/A/p")
        self.assertEqual(result, "TRAP")
        self.assertIn("UIView.layoutSubviews()", details[0])

    def test_a_trap_needs_no_records(self):
        self.tree.probe("M/A/p", status="trap")
        self.tree.edit(self.tree.result_path("M/A/p"), remove=("records",))
        self.assertEqual(self.result("M/A/p")[0], "TRAP")

    def test_a_trap_that_does_not_name_its_api_fails(self):
        for trap in (None, "", 3, ["UIView.x()"], True):
            self.tree.probe("M/A/p", status="trap", trap=trap)
            if trap is None:
                self.tree.edit(self.tree.result_path("M/A/p"), remove=("trap",))
            result, details = self.result("M/A/p")
            self.assertEqual(result, "FAIL", trap)
            self.assertIn("trap", details[0])

    def test_quarantined_wins_over_everything(self):
        self.tree.probe("M/A/pass")
        self.tree.probe("M/A/fail", actual=2)
        self.tree.probe("M/A/nogolden", golden=None)
        self.tree.probe("M/A/trap", status="trap")
        self.tree.probe("M/A/broken")
        self.tree.write(self.tree.golden_path("M/A/broken"), "{")
        self.tree.quarantine("M/A/pass", "M/A/fail", "M/A/nogolden", "M/A/trap", "M/A/broken")
        self.assertEqual(set(self.tree.results_by_id().values()), {"QUARANTINED"})
        self.assertEqual(len(self.tree.results_by_id()), 5)

    def test_quarantine_lists_exact_ids(self):
        self.tree.probe("M/A/p", actual=2)
        self.tree.probe("M/A/p2", actual=2)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "# unstable on the simulator\n\nM/A/p2 3 runs disagreed\n")
        self.assertEqual(self.tree.results_by_id(), {"M/A/p": "FAIL", "M/A/p2": "QUARANTINED"})

    def test_without_a_quarantine_list_nothing_is_excused(self):
        self.tree.probe("M/A/p", actual=2)
        self.assertFalse(os.path.exists(self.tree.path(*judge.QUARANTINE_FILE)))
        self.assertEqual(self.tree.results_by_id(), {"M/A/p": "FAIL"})

    def test_a_missing_linux_result_fails(self):
        self.tree.probe("M/A/p", actual=None)
        result, details = self.result("M/A/p")
        self.assertEqual(result, "FAIL")
        self.assertIn("no Linux result", details[0])

    def test_a_run_that_did_not_finish_fails(self):
        for status in ("crash", "timeout", None, "", "OK", "pass", True, 0, 1, ["ok"]):
            self.tree.probe("M/A/p")
            self.tree.edit(self.tree.result_path("M/A/p"), status=status)
            result, details = self.result("M/A/p")
            self.assertEqual(result, "FAIL", status)
            self.assertIn("did not finish", details[0])

    def test_a_golden_is_of_a_finished_run(self):
        for status in ("trap", "crash", None, "", True):
            self.tree.probe("M/A/p")
            self.tree.edit(self.tree.golden_path("M/A/p"), status=status)
            result, details = self.result("M/A/p")
            self.assertEqual(result, "FAIL", status)
            self.assertIn("malformed golden", details[0])
        self.tree.edit(self.tree.golden_path("M/A/p"), status="ok")
        self.assertEqual(self.result("M/A/p")[0], "PASS")

    def test_a_document_without_a_status_is_a_finished_run(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q", actual=2)
        for probe_id in ("M/A/p", "M/A/q"):
            self.tree.edit(self.tree.result_path(probe_id), remove=("status",), screenshots=["shot"])
            self.tree.edit(self.tree.golden_path(probe_id), screenshots=[])
        self.assertEqual(self.tree.results_by_id(), {"M/A/p": "PASS", "M/A/q": "FAIL"})

    def test_an_unreadable_or_malformed_document_fails_on_either_side(self):
        self.tree.probe("M/A/p")
        with open(self.tree.golden_path("M/A/p")) as f:
            good = f.read()
        whole = json.loads(good)
        without = lambda key: json.dumps({k: v for k, v in whole.items() if k != key})
        texts = ["", "{", "[]", "null", "3", '"text"', good[:-1], good + good, good.replace('{"probe"', '{"probe": "M/A/p", "probe"'),
                 without("probe"), without("schema"), without("records"), without("source_sha256"),
                 json.dumps(dict(whole, probe="M/A/q")), json.dumps(dict(whole, probe=None)), json.dumps(dict(whole, probe=["M/A/p"])),
                 json.dumps(dict(whole, schema=2)), json.dumps(dict(whole, schema="1")), json.dumps(dict(whole, schema=None)),
                 good.replace('"schema": 1', '"schema": 1.0'), good.replace('"schema": 1', '"schema": true'),
                 json.dumps(dict(whole, records={})), json.dumps(dict(whole, records=None)), json.dumps(dict(whole, records=[3])),
                 json.dumps(dict(whole, records=[{"key": "v"}])), json.dumps(dict(whole, records=[{"value": 1}])),
                 json.dumps(dict(whole, records=[{"key": "", "value": 1}])), json.dumps(dict(whole, records=records() + records())),
                 json.dumps(dict(whole, records=[{"key": "v", "kind": "exact", "value": 1}])),
                 json.dumps(dict(whole, records=[{"key": "v", "kind": None, "value": 1}])),
                 json.dumps(dict(whole, source_sha256=None)), json.dumps(dict(whole, source_sha256=1)),
                 good.replace(' 1}]', ' NaN}]'), good.replace(' 1}]', ' Infinity}]')]
        for side in (self.tree.golden_path, self.tree.result_path):
            for text in texts:
                self.tree.write(side("M/A/p"), text)
                result, details = self.result("M/A/p")
                self.assertEqual(result, "FAIL", text)
                self.assertTrue(details and details[0], text)
            with open(side("M/A/p"), "wb") as f:
                f.write(b'\xff\xfe{"probe"')
            self.assertEqual(self.result("M/A/p")[0], "FAIL")
            os.remove(side("M/A/p"))
            os.mkdir(side("M/A/p"))
            self.assertEqual(self.result("M/A/p")[0], "FAIL")
            os.rmdir(side("M/A/p"))
            self.tree.write(side("M/A/p"), good)
            self.assertEqual(self.result("M/A/p")[0], "PASS")

    def test_a_document_whose_hash_field_is_not_a_hash_is_malformed_not_stale(self):
        self.tree.probe("M/A/p")
        digest = self.tree.digest("M/A/p")
        for value in ("", digest.upper(), digest[:63], digest + "0", "g" * 64, digest + "\n"):
            for side in (self.tree.golden_path, self.tree.result_path):
                self.tree.edit(side("M/A/p"), source_sha256=value)
                result, details = self.result("M/A/p")
                self.assertEqual(result, "FAIL", value)
                self.assertIn("64 lowercase hexadecimal digits", details[0])
                self.tree.edit(side("M/A/p"), source_sha256=digest)
        self.assertEqual(self.result("M/A/p")[0], "PASS")

    def test_a_malformed_document_fails_even_when_the_result_is_a_trap(self):
        self.tree.probe("M/A/p", status="trap")
        self.assertEqual(self.result("M/A/p")[0], "TRAP")
        self.tree.edit(self.tree.result_path("M/A/p"), remove=("records",))
        self.assertEqual(self.result("M/A/p")[0], "TRAP")
        golden, trap = self.tree.golden_path("M/A/p"), self.tree.result_path("M/A/p")
        changes = [(golden, dict(schema=2)), (golden, dict(records=[])), (golden, dict(records=None)), (golden, dict(records=[3])),
                   (golden, dict(records=records() + records())), (golden, dict(records=[{"key": "v", "kind": "exact", "value": 1}])),
                   (trap, dict(schema=7)), (trap, dict(schema=None)), (trap, dict(source_sha256=""))]
        for path, change in changes:
            with open(path) as f:
                before = f.read()
            self.tree.edit(path, **change)
            result, details = self.result("M/A/p")
            self.assertEqual(result, "FAIL", change)
            self.assertIn("malformed", details[0], change)
            self.tree.write(path, before)
        self.assertEqual(self.result("M/A/p")[0], "TRAP")
        self.tree.edit(golden, schema=2, records=[])
        self.assertEqual(self.tree.status_after_run()["total"], dict(ZERO, total=1, fail=1))

    def test_a_golden_without_records_compares_nothing_and_fails(self):
        self.tree.probe("M/A/p")
        for path in (self.tree.golden_path("M/A/p"), self.tree.result_path("M/A/p")):
            self.tree.edit(path, records=[])
        result, details = self.result("M/A/p")
        self.assertEqual(result, "FAIL")
        self.assertIn("no records", details[0])

    def test_a_result_of_another_probe_fails(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q")
        os.replace(self.tree.result_path("M/A/q"), self.tree.result_path("M/A/p"))
        result, details = self.result("M/A/p")
        self.assertEqual(result, "FAIL")
        self.assertIn("must name its probe", details[0])

    def test_a_golden_of_another_probe_source_is_no_golden(self):
        self.tree.probe("M/A/p")
        self.assertEqual(self.result("M/A/p")[0], "PASS")
        self.tree.write(self.tree.source("M/A/p"), "// edited\n")
        self.tree.edit(self.tree.result_path("M/A/p"), source_sha256=self.tree.digest("M/A/p"))
        result, details = self.result("M/A/p")
        self.assertEqual(result, "NO_GOLDEN")
        self.assertIn("oracle run", details[0])
        code, out = self.tree.conform()
        self.assertEqual(code, 1)
        self.assertIn("NO_GOLDEN M/A/p", out)

    def test_a_result_of_another_probe_source_fails(self):
        self.tree.probe("M/A/p", source_sha256="0" * 64)
        result, details = self.result("M/A/p")
        self.assertEqual(result, "FAIL")
        self.assertIn("different version", details[0])
        self.tree.probe("M/A/p")
        self.tree.write(self.tree.source("M/A/p"), "// edited\n")
        self.tree.edit(self.tree.golden_path("M/A/p"), source_sha256=self.tree.digest("M/A/p"))
        self.assertEqual(self.result("M/A/p")[0], "FAIL")
        self.tree.edit(self.tree.result_path("M/A/p"), source_sha256=self.tree.digest("M/A/p"))
        self.assertEqual(self.result("M/A/p")[0], "PASS")

    def test_a_golden_copied_into_the_results_of_an_edited_probe_does_not_pass(self):
        self.tree.probe("M/A/p")
        self.tree.listing(PUBLIC, ["M/A/p"])
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)
        self.tree.write(self.tree.source("M/A/p"), "// edited\n")
        shutil.copy(self.tree.golden_path("M/A/p"), self.tree.result_path("M/A/p"))
        self.assertEqual(self.result("M/A/p")[0], "NO_GOLDEN")
        self.assertEqual(self.tree.conform("--ratchet")[0], 1)

    def test_the_float_rule_reaches_the_judge(self):
        self.tree.probe("M/A/near", golden=0.5, actual=0.500001)
        self.tree.probe("M/A/far", golden=0.5, actual=0.50001)
        self.tree.probe("M/A/typed", golden=2, actual=2.0)
        self.assertEqual(self.tree.results_by_id(), {"M/A/near": "PASS", "M/A/far": "FAIL", "M/A/typed": "FAIL"})

    def test_the_system_font_rule_applies_only_under_systemfont(self):
        text = lambda width: [{"key": "t", "kind": "text", "value": {"lines": [{"range": [0, 2]}], "width": width, "height": 20.0}}]
        ids = ("M/SystemFont/p", "M/Other/p", "M/Other/SystemFont", "SystemFont/A/p")
        for probe_id in ids:
            self.tree.probe(probe_id)
            self.tree.edit(self.tree.golden_path(probe_id), records=text(100.0))
            self.tree.edit(self.tree.result_path(probe_id), records=text(104.0))
        self.assertEqual(self.tree.results_by_id(), {"M/SystemFont/p": "PASS", "M/Other/p": "FAIL", "M/Other/SystemFont": "FAIL", "SystemFont/A/p": "FAIL"})
        for probe_id in ids:
            self.tree.edit(self.tree.result_path(probe_id), records=text(106.0))
        self.assertEqual(set(self.tree.results_by_id().values()), {"FAIL"})


class JpegPixels(Case):
    def judged(self, probe_id, kind, source, actual):
        self.tree.write(self.tree.source(probe_id, kind), source)
        for path, value in ((self.tree.golden_path(probe_id, kind), 100), (self.tree.result_path(probe_id, kind), actual)):
            self.tree.document(path, probe_id, kind, records=[{"key": "image_provider", "value": [value]}])
        return judge.judge_probe(self.tree.root, kind, probe_id, set(), self.tree.results)[0]

    def test_public_and_holdout_probes_are_judged_by_their_source_alike(self):
        for kind in (PUBLIC, HOLDOUT):
            jpeg, png = 'Data(base64Encoded: "/9j/4AAQ")\n', 'Data(base64Encoded: "iVBORw0KGgo")\n'
            self.assertEqual(self.judged("M/A/p", kind, jpeg, 102), "PASS")
            self.assertEqual(self.judged("M/A/p", kind, jpeg, 103), "FAIL")
            self.assertEqual(self.judged("M/A/p", kind, png, 101), "FAIL")


class Discovery(Case):
    def test_only_swift_files_are_probes_and_ids_come_from_paths(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/B/q")
        self.tree.write(self.tree.path("conformance", "probes", "M", "A", "notes.md"), "x")
        self.assertEqual(sorted(self.tree.results_by_id()), ["M/A/p", "M/B/q"])

    def test_a_probe_outside_an_area_is_an_error(self):
        for parts in (("M", "p.swift"), ("p.swift",), ("M", "A", "deeper", "p.swift"), ("M", "A", "bad-name.swift"), ("_holdout", "A", "p.swift")):
            with tempfile.TemporaryDirectory() as directory:
                tree = Tree(directory)
                tree.probe("M/A/ok")
                tree.probe("M/A/h", HOLDOUT)
                tree.write(tree.path("conformance", "probes", *parts), "x")
                self.unusable("/".join(("conformance", "probes") + parts), tree=tree)

    def test_a_misplaced_holdout_probe_is_an_error_that_does_not_name_it(self):
        for parts in (("M", SECRET + ".swift"), ("M", "A", "deeper", SECRET + ".swift"), ("M", "A", SECRET + "-x.swift")):
            with tempfile.TemporaryDirectory() as directory:
                tree = Tree(directory)
                tree.probe("M/A/ok")
                tree.probe("M/A/h", HOLDOUT)
                tree.write(tree.path("conformance", "holdout", *parts), "x")
                self.unusable("a path of the holdout", tree=tree)

    def test_hidden_files_and_directories_are_not_probes(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/h", HOLDOUT)
        self.tree.listing(PUBLIC, ["M/A/p"])
        for kind in (PUBLIC, HOLDOUT):
            top = self.tree.path(*judge.PROBE_DIRS[kind])
            self.tree.write(os.path.join(top, ".cache", "A", "B", "c.swift"), "x")
            self.tree.write(os.path.join(top, "M", ".hidden", "c.swift"), "x")
            self.tree.write(os.path.join(top, "M", "A", ".#p.swift"), "x")
            self.tree.write(os.path.join(top, ".top.swift"), "x")
        self.assertEqual(sorted(self.tree.results_by_id(holdout=True)), ["M/A/h", "M/A/p"])
        for args in ALL_MODES:
            code, out = self.tree.conform(*args)
            self.assertEqual(code, 0, out)

    def test_a_visible_file_under_a_visible_wrong_place_is_still_an_error(self):
        self.tree.probe("M/A/p")
        self.tree.write(self.tree.path("conformance", "probes", "M", "A", "deeper", ".x", "p.swift"), "x")
        self.assertEqual(self.tree.conform()[0], 0)
        self.tree.write(self.tree.path("conformance", "probes", "M", "A", "deeper", "p.swift"), "x")
        self.assertEqual(self.tree.conform()[0], 2)

    def test_an_id_in_both_sets_is_an_error_in_every_mode(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/" + SECRET)
        self.tree.probe("M/A/" + SECRET, HOLDOUT)
        self.unusable("in both the public set and the holdout, in: M/A")

    def test_a_linked_file_or_directory_is_an_error(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/h", HOLDOUT)
        elsewhere = self.tree.path("elsewhere")
        self.tree.write(os.path.join(elsewhere, "B", "q.swift"), "x")
        for link, target in ((("probes", "L"), elsewhere), (("probes", "M", "B"), os.path.join(elsewhere, "B")),
                             (("probes", "M", "A", "q.swift"), os.path.join(elsewhere, "B", "q.swift")),
                             (("probes", "M", "A", "dangling.swift"), os.path.join(elsewhere, "none")),
                             (("holdout", "M", "A", SECRET + ".swift"), os.path.join(elsewhere, "B", "q.swift"))):
            path = self.tree.path("conformance", *link)
            os.symlink(target, path)
            self.unusable("symbolic link")
            os.remove(path)
        self.assertEqual(self.tree.conform()[0], 0)

    def test_a_linked_probe_tree_is_an_error(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/h", HOLDOUT)
        for kind in (PUBLIC, HOLDOUT):
            top = self.tree.path(*judge.PROBE_DIRS[kind])
            os.rename(top, top + "-real")
            os.symlink(top + "-real", top)
            self.unusable("%s is not a directory" % "/".join(judge.PROBE_DIRS[kind]))
            os.remove(top)
            self.tree.write(top, "a file")
            self.unusable("%s is not a directory" % "/".join(judge.PROBE_DIRS[kind]))
            os.remove(top)
            os.rename(top + "-real", top)

    @unittest.skipIf(os.geteuid() == 0, "the superuser reads every directory")
    def test_a_directory_that_cannot_be_read_is_an_error(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/B/p")
        self.tree.probe("M/A/" + SECRET, HOLDOUT)
        for kind, parts, expect in ((PUBLIC, ("M", "B"), "conformance/probes/M/B cannot be read"), (PUBLIC, (), "conformance/probes cannot be read"),
                                    (HOLDOUT, ("M", "A"), "a path of the holdout under M/A cannot be read")):
            path = self.tree.path(*judge.PROBE_DIRS[kind], *parts)
            os.chmod(path, 0)
            try:
                self.unusable(expect)
            finally:
                os.chmod(path, 0o755)

    def test_a_missing_conformance_directory_is_an_error(self):
        with tempfile.TemporaryDirectory() as directory:
            for args in ALL_MODES:
                proc = subprocess.run([sys.executable, "-B", CONFORM, "--root", directory] + list(args), text=True, capture_output=True)
                self.assertEqual(proc.returncode, 2, args)
                self.assertIn("has no conformance directory", proc.stderr)
            self.assertEqual(os.listdir(directory), [])
            missing = os.path.join(directory, "none")
            proc = subprocess.run([sys.executable, "-B", CONFORM, "--root", missing], text=True, capture_output=True)
            self.assertEqual(proc.returncode, 2)

    def test_a_missing_probe_tree_is_an_error_except_to_the_ratchet(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/h", HOLDOUT)
        for kind in (PUBLIC, HOLDOUT):
            top = self.tree.path(*judge.PROBE_DIRS[kind])
            os.rename(top, top + "-away")
            self.unusable("%s is missing" % "/".join(judge.PROBE_DIRS[kind]), *[m for m in ALL_MODES if m != ("--ratchet",)])
            code, out = self.tree.conform("--ratchet")
            self.assertEqual(code, 0, out)
            self.assertIn("ratchet ok (0 probes listed)", out)
            self.tree.listing(kind, ["M/A/p" if kind == PUBLIC else "M/A/h"])
            code, out = self.tree.conform("--ratchet")
            self.assertEqual(code, 1, out)
            self.assertIn("RATCHET", out)
            os.remove(self.tree.path(*judge.PASSING_FILES[kind]))
            os.rename(top + "-away", top)

    def test_a_tree_without_probes(self):
        self.assertEqual(self.tree.conform("--no-write")[0], 0)
        self.assertEqual(self.tree.files(), {})
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 0)
        self.assertIn("ratchet ok (0 probes listed)", out)
        self.assertEqual(self.tree.conform("--filter", "M/A")[0], 1)
        self.assertEqual(self.tree.conform(*GATE)[0], 1)
        code, out = self.tree.conform()
        self.assertEqual(code, 0)
        self.assertIn("0/0 PASS", out)
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.tree.status(), {"total": ZERO, "holdout_total": ZERO, "modules": {}})


class Lists(Case):
    """PASSING.txt and quarantine.txt (R44): a list that cannot be trusted stops every mode."""

    def setUp(self):
        super().setUp()
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/" + SECRET, HOLDOUT)

    def paths(self):
        return (judge.PASSING_FILES[PUBLIC], judge.PASSING_FILES[HOLDOUT], judge.QUARANTINE_FILE, judge.QUARANTINE_FILES[HOLDOUT])

    def test_a_word_that_is_not_a_probe_id_is_an_error(self):
        for parts in self.paths():
            for line in ("not-an-id", "M/A", "M/A/p/q", "M/A/p: unstable", "../A/p", "M/A/p.swift", "/M/A/p", "M//p"):
                self.tree.write(self.tree.path(*parts), "M/A/p\n%s\n" % line)
                self.unusable("%s:2:" % "/".join(parts))
            os.remove(self.tree.path(*parts))

    def test_an_id_listed_twice_is_an_error(self):
        for parts in self.paths():
            self.tree.write(self.tree.path(*parts), "M/A/p\n# comment\nM/A/p again\n")
            self.unusable("%s:3:" % "/".join(parts))
            os.remove(self.tree.path(*parts))

    def test_errors_of_the_holdout_list_do_not_quote_it(self):
        for text in ("M/A/%s.swift\n" % SECRET, "M/A/%s\nM/A/%s\n" % (SECRET, SECRET)):
            self.tree.write(self.tree.path(*judge.PASSING_FILES[HOLDOUT]), text)
            self.unusable("PASSING.txt:")
        self.tree.write(self.tree.path(*judge.PASSING_FILES[PUBLIC]), "M/A/visible.swift\n")
        os.remove(self.tree.path(*judge.PASSING_FILES[HOLDOUT]))
        self.unusable("'M/A/visible.swift' is not a probe id")
        os.remove(self.tree.path(*judge.PASSING_FILES[PUBLIC]))
        for text in ("M/A/%s.swift\n" % SECRET, "M/A/%s\nM/A/%s\n" % (SECRET, SECRET)):
            self.tree.write(self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT]), text)
            self.unusable("_holdout/quarantine.txt:")

    def test_a_list_that_cannot_be_read_is_an_error(self):
        for parts in self.paths():
            path = self.tree.path(*parts)
            os.makedirs(path)
            self.unusable("%s cannot be read" % "/".join(parts))
            os.rmdir(path)
            with open(path, "wb") as f:
                f.write(b"M/A/p\n\xff\xfe\n")
            self.unusable("%s cannot be read: it is not UTF-8 text" % "/".join(parts))
            os.remove(path)
            os.symlink(os.path.join(self.tree.root, "nowhere"), path)
            self.unusable("%s cannot be read" % "/".join(parts))
            os.remove(path)

    def test_comments_blank_lines_and_notes_are_allowed(self):
        self.tree.write(self.tree.path(*judge.PASSING_FILES[PUBLIC]), "# passing\n\n  M/A/p   since cycle 3 # note\n\n")
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "\n#M/A/p\n")
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 0, out)
        self.assertIn("1 probes listed", out)

    def test_a_list_that_vanished_after_a_recorded_run_is_an_error(self):
        self.assertEqual(self.tree.conform("--holdout")[0], 0)
        for kind in (PUBLIC, HOLDOUT):
            path = self.tree.path(*judge.PASSING_FILES[kind])
            os.rename(path, path + ".away")
            self.unusable("%s is missing though STATUS.json records a run that wrote it" % "/".join(judge.PASSING_FILES[kind]))
            os.rename(path + ".away", path)
        for args in ALL_MODES:
            self.assertEqual(self.tree.conform(*args)[0], 0, args)

    def test_the_holdout_list_is_not_expected_before_a_holdout_run(self):
        self.assertEqual(self.tree.conform()[0], 0)
        self.assertIsNone(self.tree.listed(HOLDOUT))
        for args in ALL_MODES:
            self.assertEqual(self.tree.conform(*args)[0], 0, args)

    def test_a_run_that_lists_nothing_still_writes_its_list(self):
        self.tree.probe("M/A/p", actual=2)
        self.assertEqual(self.tree.conform()[0], 1)
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)


class HoldoutQuarantine(Case):
    """The holdout's quarantine list (PROMPT.md §7.4): the oracle writes the line of a holdout
    probe there and never into conformance/quarantine.txt, and the comparator reads both."""

    NOTE = " oracle: 3 runs did not agree\n"

    def setUp(self):
        super().setUp()
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/unstable", actual=2)
        self.tree.probe("M/A/" + SECRET, HOLDOUT, actual=2)
        self.tree.probe("M/A/kept", HOLDOUT)

    def held_list(self, text):
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT]), text)

    def public_list(self, text):
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), text)

    def test_the_list_is_beside_the_holdouts_list_of_passing_probes_where_implementers_do_not_read(self):
        self.assertEqual(judge.QUARANTINE_FILES[HOLDOUT][:-1], judge.PASSING_FILES[HOLDOUT][:-1])
        self.assertEqual(judge.QUARANTINE_FILES[PUBLIC], judge.QUARANTINE_FILE)
        hook = os.path.join(os.path.dirname(os.path.dirname(HERE)), ".claude", "hooks", "pretool.py")
        with open(hook) as f:
            text = f.read()
        pattern = __import__("re").search(r'(?m)^HOLDOUT_PATH = re\.compile\(r"(.*)"\)$', text).group(1)
        self.assertRegex("/".join(judge.QUARANTINE_FILES[HOLDOUT]), pattern)
        self.assertNotRegex("/".join(judge.QUARANTINE_FILE), pattern)

    def test_a_line_of_the_holdouts_list_quarantines_its_probe(self):
        self.held_list("M/A/" + SECRET + self.NOTE)
        self.assertEqual(self.tree.results_by_id(holdout=True), {"M/A/p": "PASS", "M/A/unstable": "FAIL", "M/A/" + SECRET: "QUARANTINED", "M/A/kept": "PASS"})
        self.public_list("M/A/unstable" + self.NOTE)
        self.assertEqual(self.tree.results_by_id(holdout=True), {"M/A/p": "PASS", "M/A/unstable": "QUARANTINED", "M/A/" + SECRET: "QUARANTINED", "M/A/kept": "PASS"})
        code, out = self.tree.conform("--holdout")
        self.assertEqual(code, 0, out)
        self.assertNotIn(SECRET, out)
        self.assertEqual(self.tree.listed(HOLDOUT), ["M/A/kept"])

    def test_a_line_in_either_list_quarantines_a_probe_of_either_set(self):
        # A probe that moved out of the holdout keeps the line its oracle run wrote there.
        self.held_list("M/A/unstable" + self.NOTE)
        self.assertEqual(self.tree.results_by_id()["M/A/unstable"], "QUARANTINED")
        self.held_list("")
        self.public_list("M/A/" + SECRET + self.NOTE)
        self.assertEqual(self.tree.results_by_id(holdout=True)["M/A/" + SECRET], "QUARANTINED")

    def test_a_listed_holdout_probe_leaves_the_list_of_passing_probes_when_quarantined_there(self):
        self.tree.probe("M/A/" + SECRET, HOLDOUT)
        self.assertEqual(self.tree.conform("--holdout")[0], 1)
        self.assertIn("M/A/" + SECRET, self.tree.listed(HOLDOUT))
        self.tree.probe("M/A/" + SECRET, HOLDOUT, actual=2)
        self.assertNotEqual(self.tree.conform("--ratchet")[0], 0)
        self.held_list("M/A/" + SECRET + self.NOTE)
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 0, out)
        self.assertEqual(self.tree.conform("--holdout", "--filter", "M/A/kept")[0], 0)
        self.assertEqual(self.tree.listed(HOLDOUT), ["M/A/kept"])

    def test_an_id_in_both_lists_is_an_error_that_names_no_id(self):
        self.held_list("M/A/" + SECRET + self.NOTE)
        self.public_list("M/A/unstable" + self.NOTE + "M/A/" + SECRET + self.NOTE)
        self.unusable("conformance/quarantine.txt and conformance/goldens/_holdout/quarantine.txt list 1 id alike")
        self.held_list("M/A/" + SECRET + self.NOTE + "M/A/unstable\n")
        self.unusable("list 2 ids alike")

    def test_another_spelling_of_the_holdouts_list_is_an_error(self):
        self.held_list("")
        self.tree.write(self.tree.path("conformance", "goldens", "_holdout", "Quarantine.txt"), "")
        self.unusable("differs only in case from quarantine.txt")


class MoveQuarantine(Case):
    """tools/conform --move-quarantine: the lines an oracle wrote for holdout probes into
    conformance/quarantine.txt go to the holdout's list, and no holdout id stays in the public one."""

    NOTE = " oracle: 3 runs did not agree\n"

    def setUp(self):
        super().setUp()
        self.tree.probe("M/A/p", golden=None)
        self.tree.probe("M/A/q", golden=None)
        self.tree.probe("M/A/" + SECRET, HOLDOUT, golden=None)
        self.tree.probe("M/B/" + SECRET, HOLDOUT, golden=None)
        self.tree.probe("M/A/kept", HOLDOUT)

    def held(self):
        path = self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT])
        return self.tree.read(*judge.QUARANTINE_FILES[HOLDOUT]) if os.path.lexists(path) else None

    def move(self, *more):
        code, out = self.tree.conform("--move-quarantine", *more)
        self.assertNotIn(SECRET, out)
        return code, out

    def test_the_holdout_lines_move_and_every_other_byte_stays(self):
        public = ("# kept as it is\nM/A/p" + self.NOTE + "M/A/%s" % SECRET + self.NOTE + "\n  M/B/%s note # c\n" % SECRET
                  + "M/A/q" + self.NOTE + "M/A/gone" + self.NOTE)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), public)
        self.assertEqual(self.move(), (0, "conform: 2 lines of conformance/quarantine.txt named holdout probes and moved to "
                                          "conformance/goldens/_holdout/quarantine.txt\n"))
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "# kept as it is\nM/A/p" + self.NOTE + "\n" + "M/A/q" + self.NOTE + "M/A/gone" + self.NOTE)
        self.assertEqual(self.held(), "M/A/%s" % SECRET + self.NOTE + "  M/B/%s note # c\n" % SECRET)
        self.assertNotIn(SECRET, self.tree.read(*judge.QUARANTINE_FILE))
        self.assertEqual(self.tree.results_by_id(holdout=True), {"M/A/p": "QUARANTINED", "M/A/q": "QUARANTINED", "M/A/" + SECRET: "QUARANTINED",
                                                                 "M/B/" + SECRET: "QUARANTINED", "M/A/kept": "PASS"})
        # Again, nothing is left to move, and nothing changes.
        before = self.tree.files()
        self.assertEqual(self.move(), (0, "conform: 0 lines of conformance/quarantine.txt named holdout probes and moved to "
                                          "conformance/goldens/_holdout/quarantine.txt\n"))
        self.assertEqual(self.tree.files(), before)

    def test_lines_are_appended_to_the_holdouts_list_and_an_id_it_has_is_not_added_twice(self):
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT]), "# held\nM/B/%s first" % SECRET)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "M/A/%s" % SECRET + self.NOTE + "M/B/%s" % SECRET + self.NOTE)
        self.assertEqual(self.move()[0], 0)
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "")
        self.assertEqual(self.held(), "# held\nM/B/%s first\nM/A/%s" % (SECRET, SECRET) + self.NOTE)
        # Judged: 1, since M/A/p and M/A/q have no golden and no line.
        self.assertEqual(self.tree.conform("--holdout")[0], 1)
        self.assertEqual({k: v for k, v in self.tree.results_by_id(holdout=True).items() if SECRET in k}, {"M/A/" + SECRET: "QUARANTINED", "M/B/" + SECRET: "QUARANTINED"})

    def test_a_tree_without_holdout_lines_or_without_a_list_is_left_as_it_is(self):
        before = self.tree.files()
        self.assertEqual(self.move()[0], 0)
        self.assertEqual(self.tree.files(), before)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "M/A/p" + self.NOTE)
        before = self.tree.files()
        self.assertEqual(self.move()[0], 0)
        self.assertEqual(self.tree.files(), before)
        self.assertIsNone(self.held())

    def test_an_unusable_list_or_tree_stops_it_and_nothing_is_written(self):
        cases = ((judge.QUARANTINE_FILE, "M/A/%s\nnot-an-id\n" % SECRET, "conformance/quarantine.txt:2:"),
                 (judge.QUARANTINE_FILE, "M/A/%s\nM/A/%s\n" % (SECRET, SECRET), "listed twice"),
                 (judge.QUARANTINE_FILES[HOLDOUT], "M/A/%s.swift\n" % SECRET, "_holdout/quarantine.txt:1:"))
        for parts, text, expect in cases:
            with self.subTest(expect=expect):
                for listed in judge.QUARANTINE_FILES.values():
                    if os.path.lexists(self.tree.path(*listed)):
                        os.remove(self.tree.path(*listed))
                if parts != judge.QUARANTINE_FILE:
                    self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "M/A/%s\n" % SECRET)
                self.tree.write(self.tree.path(*parts), text)
                before = self.tree.files()
                code, out = self.move()
                self.assertEqual(code, 2, out)
                self.assertIn(expect, out)
                self.assertEqual(self.tree.files(), before)
        os.remove(self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT]))
        self.tree.write(self.tree.source("M/A/p", HOLDOUT), "// twice\n")
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "M/A/%s\n" % SECRET)
        os.symlink("p.swift", self.tree.source("M/A/link", HOLDOUT))
        before = self.tree.files()
        code, out = self.move()
        self.assertEqual(code, 2, out)
        self.assertEqual(self.tree.files(), before)

    def test_a_move_that_stopped_half_way_is_carried_on(self):
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT]), "M/A/%s" % SECRET + self.NOTE)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "M/A/p" + self.NOTE + "M/A/%s" % SECRET + self.NOTE)
        self.assertEqual(self.tree.conform("--holdout")[0], 2)
        self.assertEqual(self.move()[0], 0)
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "M/A/p" + self.NOTE)
        self.assertEqual(self.held(), "M/A/%s" % SECRET + self.NOTE)
        # Judged again: 1, since the probes without a line have no golden.
        self.assertEqual(self.tree.conform("--holdout")[0], 1)
        self.assertEqual(self.tree.results_by_id(holdout=True)["M/A/" + SECRET], "QUARANTINED")

    def test_it_goes_with_no_other_option_but_root(self):
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "M/A/%s\n" % SECRET)
        before = self.tree.files()
        for more in (("--holdout",), ("--filter", "M/A"), ("--ratchet",), ("--no-write",), ("--record",), ("--json",), ("--discard", "M/A/p"),
                     ("--modules", "M"), ("--changed", "M"), ("--regressions",), ("--target-areas",), ("--selftest",), ("--timeout", "5")):  # limit: rejected input, nothing runs
            with self.subTest(more=more):
                code, out = self.move(*more)
                self.assertEqual(code, 2, out)
                self.assertIn("--move-quarantine moves lines of the tree's quarantine lists and nothing else", out)
                self.assertEqual(self.tree.files(), before)


class Status(Case):
    """STATUS.json is read back by every run (R44): only what the comparator writes is accepted."""

    def setUp(self):
        super().setUp()
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q", actual=2)
        self.tree.probe("M/A/h", HOLDOUT)
        self.assertEqual(self.tree.conform("--holdout")[0], 1)
        self.path = self.tree.path(*judge.STATUS_FILE)
        self.good = self.tree.read(*judge.STATUS_FILE)

    def test_what_a_run_writes_is_accepted_by_the_next(self):
        for args in (("--ratchet",), GATE, ("--holdout",)):
            self.assertIn(self.tree.conform(*args)[0], (0, 1), args)
        self.assertEqual(self.tree.read(*judge.STATUS_FILE), self.good)

    def test_a_damaged_status_is_an_error(self):
        status = json.loads(self.good)
        counts = status["modules"]["M"]["areas"]["A"]["public"]

        def changed(change):
            document = json.loads(self.good)
            change(document)
            return json.dumps(document)

        def area(document):
            return document["modules"]["M"]["areas"]["A"]

        texts = ["", "{", "[]", "null", "{}", '{"modules": []}', '{"modules": {}}', self.good[:-3], self.good.replace('"modules"', '"total": {}, "modules"'),
                 changed(lambda d: d.pop("total")), changed(lambda d: d.pop("holdout_total")), changed(lambda d: d.update(extra=1)),
                 changed(lambda d: d["total"].update(total=3)), changed(lambda d: d["modules"]["M"].update({"pass": 2})),
                 changed(lambda d: d["modules"]["M"].pop("holdout")), changed(lambda d: d["modules"]["M"].update(areas={})),
                 changed(lambda d: d["modules"]["M"].update(areas=[])), changed(lambda d: d["modules"].update(M=None)),
                 changed(lambda d: d["modules"].update({"M-x": d["modules"]["M"]})),
                 changed(lambda d: area(d).update(public="2")), changed(lambda d: area(d).update(public=None)),
                 changed(lambda d: area(d).update(other=counts)), changed(lambda d: area(d).clear()),
                 changed(lambda d: area(d)["public"].update({"pass": "1"})), changed(lambda d: area(d)["public"].update({"pass": True, "fail": 1})),
                 changed(lambda d: area(d)["public"].update({"pass": -1, "fail": 3})), changed(lambda d: area(d)["public"].update(total=3)),
                 changed(lambda d: area(d)["public"].pop("trap")), changed(lambda d: area(d)["public"].update(skipped=0)),
                 changed(lambda d: area(d).update(holdout=dict(ZERO))),
                 self.good.replace('"trap": 0', '"trap": 0.0'), self.good.replace('"trap": 0', '"trap": 0e99999999999999999999'),
                 self.good.replace('"trap": 0', '"trap": 1e99999999999999999999'), self.good.replace('"trap": 0', '"trap": NaN'),
                 self.good.replace('"trap": 0', '"trap": %s' % ("9" * 65))]
        for text in texts:
            self.assertNotEqual(text, self.good)
            self.tree.write(self.path, text)
            self.unusable("conformance/STATUS.json")
        with open(self.path, "wb") as f:
            f.write(b"\xff\xfe")
        self.unusable("conformance/STATUS.json cannot be read")
        os.remove(self.path)
        os.mkdir(self.path)
        self.unusable("conformance/STATUS.json cannot be read")

    def test_a_consistent_edit_of_the_counts_is_all_the_judge_cannot_see(self):
        self.tree.write(self.path, json.dumps(json.loads(self.good), indent=4))
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)


    def test_counts(self):
        with tempfile.TemporaryDirectory() as directory:
            tree = Tree(directory)
            tree.probe("M/A/pass")
            tree.probe("M/A/pass2")
            tree.probe("M/A/fail", actual=2)
            tree.probe("M/B/nogolden", golden=None)
            tree.probe("M/B/trap", status="trap")
            tree.probe("N/C/quarantined")
            tree.probe("M/A/h1", HOLDOUT)
            tree.probe("M/A/h2", HOLDOUT, actual=2)
            tree.probe("N/D/h", HOLDOUT, status="trap")
            tree.quarantine("N/C/quarantined")
            tree.conform("--holdout")
            status = tree.status()
            self.assertEqual(sorted(status), ["holdout_total", "modules", "total"])
            self.assertEqual(status["modules"]["M"]["areas"]["A"], {"public": dict(ZERO, total=3, **{"pass": 2}, fail=1), "holdout": dict(ZERO, total=2, **{"pass": 1}, fail=1)})
            self.assertEqual(status["modules"]["M"]["areas"]["B"], {"public": dict(ZERO, total=2, no_golden=1, trap=1)})
            self.assertEqual(status["modules"]["N"]["areas"], {"C": {"public": dict(ZERO, total=1, quarantined=1)}, "D": {"holdout": dict(ZERO, total=1, trap=1)}})
            module = {k: v for k, v in status["modules"]["M"].items() if k != "areas"}
            self.assertEqual(module, dict(ZERO, total=5, **{"pass": 2}, fail=1, no_golden=1, trap=1, holdout=dict(ZERO, total=2, **{"pass": 1}, fail=1)))
            self.assertEqual(status["total"], dict(ZERO, total=6, **{"pass": 2}, fail=1, no_golden=1, trap=1, quarantined=1))
            self.assertEqual(status["holdout_total"], dict(ZERO, total=3, **{"pass": 1}, fail=1, trap=1))

    def test_the_real_readme_status_tool_shows_the_public_counts(self):
        tools = os.path.dirname(HERE)
        os.makedirs(self.tree.path("tools"))
        shutil.copy(os.path.join(tools, "readme-status"), self.tree.path("tools", "readme-status"))
        self.tree.write(self.tree.path("BACKLOG.md"), "# BACKLOG\n\n## Completed milestones: M0\n")
        self.tree.write(self.tree.path("README.md"), "<!-- status:begin (generated by tools/readme-status) -->\n<!-- status:end -->\n")
        proc = subprocess.run([sys.executable, "-B", self.tree.path("tools", "readme-status")], text=True, capture_output=True)
        self.assertEqual((proc.returncode, proc.stderr), (0, ""))
        self.assertIn("| M | 2 | 1 | 50.0% |", self.tree.read("README.md"))
        self.assertIn("- Milestone in progress: M1\n- Milestones complete: M0\n", self.tree.read("README.md"))


class BuildMark(Case):
    """The mark of the build an area's counts were obtained on (README.md, "STATUS.json"): written
    for exactly the areas a writing run judged in full on the build for the Nashi target, read
    back by every run, and absent for the official toolchain's build."""

    def setUp(self):
        super().setUp()
        for area in ("M/A", "M/B", "N/A"):
            self.tree.probe(area + "/p")
            self.tree.probe(area + "/q", actual=2)
            self.tree.probe(area + "/h", HOLDOUT)

    def run_on(self, *target_areas, **options):
        options.setdefault("holdout", True)
        return judge.run(self.tree.root, target_areas=target_areas, **options)

    def marks(self):
        """area -> the members of the area in the file that are no set."""
        return {"%s/%s" % (module, name): {key: value for key, value in area.items() if key not in (PUBLIC, HOLDOUT)}
                for module, entry in self.tree.status()["modules"].items() for name, area in entry["areas"].items()}

    def sets(self, area):
        module, name = area.split("/")
        return sorted(set(self.tree.status()["modules"][module]["areas"][name]) & {PUBLIC, HOLDOUT})

    def test_a_run_with_no_area_of_the_target_writes_the_file_it_wrote_before_the_mark_existed(self):
        self.run_on()
        written = self.tree.read(*judge.STATUS_FILE)
        self.assertNotIn("build", written)
        self.assertEqual(self.marks(), {"M/A": {}, "M/B": {}, "N/A": {}})
        # Byte for byte what the areas and their counts alone render to.
        counts = {area: {kind: dict(ZERO, total=total, **{"pass": passing, "fail": total - passing})
                         for kind, total, passing in ((PUBLIC, 2, 1), (HOLDOUT, 1, 1))} for area in ("M/A", "M/B", "N/A")}
        self.assertEqual(written, json.dumps(judge.render_status(counts), indent=1, sort_keys=True) + "\n")

    def test_exactly_the_areas_judged_in_full_on_the_target_are_marked(self):
        self.run_on("M/B")
        self.assertEqual(self.marks(), {"M/A": {}, "M/B": {"build": "target"}, "N/A": {}})
        self.assertEqual((judge.BUILD, judge.TARGET_BUILD), ("build", "target"))
        document = self.tree.status()
        # The mark is the area's alone, and the counts are what they are without it.
        self.assertEqual(sorted(document), ["holdout_total", "modules", "total"])
        self.assertNotIn("build", document["modules"]["M"])
        self.assertEqual((document["total"]["total"], document["modules"]["M"]["total"], document["modules"]["M"]["holdout"]["total"]), (6, 4, 2))
        self.assertEqual(document["modules"]["M"]["areas"]["B"]["public"], document["modules"]["M"]["areas"]["A"]["public"])

    def test_a_file_with_marks_is_read_back_by_every_run_and_written_again_as_it_was(self):
        self.run_on("M/B", "N/A")
        good = self.tree.read(*judge.STATUS_FILE)
        self.assertEqual(sorted(area for area, by_set in judge.read_status(self.tree.root).items() if by_set.get(judge.BUILD) == judge.TARGET_BUILD), ["M/B", "N/A"])
        for args in (("--ratchet",), GATE, ("--no-write", "--holdout")):
            self.assertIn(self.tree.conform(*args)[0], (0, 1), args)
            self.assertEqual(self.tree.read(*judge.STATUS_FILE), good)
        self.run_on("M/B", "N/A")
        self.assertEqual(self.tree.read(*judge.STATUS_FILE), good)

    def test_a_mark_that_the_comparator_does_not_write_is_an_error(self):
        self.run_on("M/B")
        good = self.tree.read(*judge.STATUS_FILE)
        path = self.tree.path(*judge.STATUS_FILE)

        def changed(change):
            document = json.loads(good)
            change(document, document["modules"]["M"]["areas"])
            return json.dumps(document, indent=1, sort_keys=True) + "\n"

        texts = [changed(lambda d, areas: areas["B"].update(build=value)) for value in ("toolchain", "Target", "", None, True, 1, ["target"], {"target": 1})]
        texts += [changed(lambda d, areas: areas["A"].update(build=value)) for value in ("toolchain", None, False)]
        texts += [changed(lambda d, areas: areas.update(B={"build": "target"})), changed(lambda d, areas: areas["B"].update(Build="target")),
                  changed(lambda d, areas: d["modules"]["M"].update(build="target")), changed(lambda d, areas: d.update(build="target")),
                  changed(lambda d, areas: d["total"].update(build="target")), changed(lambda d, areas: areas["B"]["public"].update(build="target"))]
        for text in texts:
            self.assertNotEqual(text, good)
            self.tree.write(path, text)
            self.unusable("conformance/STATUS.json is not what the comparator writes")
        self.tree.write(path, good)
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)
        # The mark on another area is a file the comparator writes too: only its form is checked.
        self.tree.write(path, changed(lambda d, areas: areas["A"].update(build="target")))
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)

    def test_an_area_that_a_run_did_not_judge_in_full_keeps_its_mark(self):
        self.run_on("M/B", "N/A")
        marked = {"M/A": {}, "M/B": {"build": "target"}, "N/A": {"build": "target"}}
        # Another area, another module, and one probe of the area itself: none of them judges M/B in full.
        for prefix in ("M/A", "N", "N/A", "M/B/p", "M/A/p"):
            with self.subTest(prefix=prefix):
                self.run_on(*(["N/A"] if prefix.startswith("N") else []), prefix=prefix)
                self.assertEqual(self.marks(), marked)

    def test_an_area_judged_in_full_on_the_other_build_loses_its_mark(self):
        for prefix in (None, "M", "M/B"):
            with self.subTest(prefix=prefix):
                self.run_on("M/B", "N/A")
                self.run_on(*([] if prefix is None else ["N/A"]), prefix=prefix)
                self.assertEqual(self.marks(), {"M/A": {}, "M/B": {}, "N/A": {} if prefix is None else {"build": "target"}})
        # An area of the target that the run names and did not judge is not marked by it.
        self.run_on("M/B", prefix="M/A")
        self.assertEqual(self.marks()["M/B"], {})
        self.run_on("M/C")
        self.assertEqual(self.marks(), {"M/A": {}, "M/B": {}, "N/A": {}})

    def test_a_run_through_the_command_for_which_no_runner_ran_marks_nothing_and_takes_the_mark_away(self):
        self.run_on("M/B", "N/A")
        self.assertEqual(self.tree.conform("--holdout", "--filter", "M")[0], 1)
        self.assertEqual(self.marks(), {"M/A": {}, "M/B": {}, "N/A": {"build": "target"}})
        self.tree.conform("--holdout")
        self.assertEqual(self.marks(), {"M/A": {}, "M/B": {}, "N/A": {}})

    def test_the_holdout_counts_of_the_other_build_do_not_outlive_a_change_of_the_mark(self):
        self.run_on()
        self.assertEqual(self.sets("M/B"), ["holdout", "public"])
        # Judged again without its holdout on the same build: the holdout counts are kept, as before.
        self.run_on(holdout=False)
        self.assertEqual(self.sets("M/B"), ["holdout", "public"])
        # On the target without its holdout: the counts that are kept would be the toolchain's.
        self.run_on("M/B", holdout=False)
        self.assertEqual((self.sets("M/B"), self.sets("M/A"), self.marks()["M/B"]), (["public"], ["holdout", "public"], {"build": "target"}))
        self.assertEqual(self.tree.status()["holdout_total"]["total"], 2)
        self.run_on("M/B")
        self.assertEqual(self.sets("M/B"), ["holdout", "public"])
        self.run_on("M/B", holdout=False)
        self.assertEqual(self.sets("M/B"), ["holdout", "public"])
        # And back: the holdout counts of the target do not stand under an area without the mark.
        self.run_on(holdout=False)
        self.assertEqual((self.sets("M/B"), self.marks()["M/B"]), (["public"], {}))

    def test_an_area_whose_probes_are_gone_leaves_no_mark_behind(self):
        self.run_on("M/B")
        for name, kind in (("p", PUBLIC), ("q", PUBLIC), ("h", HOLDOUT)):
            os.remove(self.tree.source("M/B/" + name, kind))
        self.run_on("M/B")
        self.assertEqual(self.marks(), {"M/A": {}, "N/A": {}})
        self.assertEqual(self.tree.conform("--ratchet")[0], 1)

    def test_a_run_that_writes_nothing_marks_nothing(self):
        self.run_on()
        good = self.tree.read(*judge.STATUS_FILE)
        self.run_on("M/B", write=False)
        for mode in ("ratchet", "gate"):
            self.run_on("M/B", mode=mode, prefix="M/B" if mode == "gate" else None)
        self.assertEqual(self.tree.read(*judge.STATUS_FILE), good)

    def test_the_real_readme_status_tool_reads_a_file_with_marks_as_it_reads_one_without(self):
        os.makedirs(self.tree.path("tools"))
        shutil.copy(os.path.join(os.path.dirname(HERE), "readme-status"), self.tree.path("tools", "readme-status"))
        self.tree.write(self.tree.path("BACKLOG.md"), "# BACKLOG\n\n## Completed milestones: M0\n")
        blocks = []
        for target_areas in ((), ("M/B", "N/A")):
            self.run_on(*target_areas)
            self.assertEqual("build" in self.tree.read(*judge.STATUS_FILE), bool(target_areas))
            self.tree.write(self.tree.path("README.md"), "<!-- status:begin (generated by tools/readme-status) -->\n<!-- status:end -->\n")
            proc = subprocess.run([sys.executable, "-B", self.tree.path("tools", "readme-status")], text=True, capture_output=True)
            self.assertEqual((proc.returncode, proc.stdout, proc.stderr), (0, "", ""))
            blocks.append(self.tree.read("README.md"))
        self.assertIn("| M | 4 | 2 | 50.0% |\n| N | 2 | 1 | 50.0% |\n", blocks[0])
        self.assertEqual(blocks[1], blocks[0])

    def test_areas_of_the_target_that_are_no_areas_are_refused(self):
        for wrong in ("M/B", ["M"], ["M/B/p"], ["M/B", ""], [None], [b"M/B"], ["M/B\n"], [7]):
            with self.subTest(wrong=wrong):
                with self.assertRaises(judge.ConformError):
                    judge.run(self.tree.root, target_areas=wrong, write=False)


class Filter(Case):
    def setUp(self):
        super().setUp()
        for probe_id in ("Foundation/IndexSet/a", "Foundation/IndexSet/ab", "Foundation/IndexSetExtra/a", "Foundation/Data/a", "FoundationX/Data/a"):
            self.tree.probe(probe_id)

    def ids(self, prefix):
        return sorted(self.tree.results_by_id(prefix=prefix))

    def test_module_area_and_probe(self):
        self.assertEqual(len(self.ids(None)), 5)
        self.assertEqual(self.ids("Foundation"), ["Foundation/Data/a", "Foundation/IndexSet/a", "Foundation/IndexSet/ab", "Foundation/IndexSetExtra/a"])
        self.assertEqual(self.ids("Foundation/IndexSet"), ["Foundation/IndexSet/a", "Foundation/IndexSet/ab"])
        self.assertEqual(self.ids("Foundation/IndexSet/"), ["Foundation/IndexSet/a", "Foundation/IndexSet/ab"])
        self.assertEqual(self.ids("Foundation/IndexSet/a"), ["Foundation/IndexSet/a"])

    def test_a_filter_that_matches_nothing_fails(self):
        for prefix in ("Found", "Foundation/Index", "UIKit", "Foundation/IndexSet/zzz"):
            for extra in ((), ("--no-write",), ("--holdout",)):
                code, out = self.tree.conform("--filter", prefix, *extra)
                self.assertEqual(code, 1, prefix)
                self.assertIn("no probes match", out)

    def test_an_unusable_filter_is_an_error(self):
        for prefix in ("../x", "..", "/abs", "a//b", "a b", "*", "", "a/b/c/d", "a.b", "/", "a/b//"):
            self.assertEqual(self.tree.conform("--filter", prefix)[0], 2, prefix)
        self.assertEqual(self.tree.files().get("conformance/STATUS.json"), None)

    def test_failures_outside_the_filter_do_not_count(self):
        self.tree.probe("Foundation/Data/a", actual=2)
        self.assertEqual(self.tree.conform("--filter", "Foundation/IndexSet")[0], 0)
        self.assertEqual(self.tree.conform("--filter", "Foundation")[0], 1)
        self.assertEqual(self.tree.conform()[0], 1)


class ExitCodeAndOutput(Case):
    def test_exit_code_follows_the_results(self):
        self.tree.probe("M/A/p")
        self.assertEqual(self.tree.conform()[0], 0)
        for change, word in ((dict(actual=2), "FAIL"), (dict(golden=None), "NO_GOLDEN"), (dict(status="trap"), "TRAP"), (dict(actual=None), "FAIL")):
            with tempfile.TemporaryDirectory() as directory:
                tree = Tree(directory)
                tree.probe("M/A/p")
                tree.probe("M/A/q", **change)
                for extra in ((), ("--no-write",), ("--json",)):
                    code, out = tree.conform(*extra)
                    self.assertEqual(code, 1, change)
                    self.assertIn(word, out)

    def test_quarantined_probes_do_not_fail_a_run(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q", actual=2)
        self.tree.quarantine("M/A/q")
        code, out = self.tree.conform()
        self.assertEqual(code, 0, out)
        self.assertIn("1 QUARANTINED", out)
        self.assertIn("QUARANTINED M/A/q", out)

    def test_failures_are_printed_with_their_differences(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q", golden="left", actual="right")
        code, out = self.tree.conform()
        self.assertIn("FAIL M/A/q", out)
        self.assertIn('expected "left", got "right"', out)
        self.assertNotIn("PASS M/A/p", out)
        self.assertIn("PASS M/A/p", self.tree.conform("--verbose")[1])

    def test_json_output(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q", actual=2)
        code, data = self.tree.json()
        self.assertEqual(code, 1)
        self.assertFalse(data["ok"])
        self.assertEqual({p["id"]: p["result"] for p in data["probes"]}, {"M/A/p": "PASS", "M/A/q": "FAIL"})
        self.assertEqual(data["areas"]["M/A"]["public"], dict(ZERO, total=2, **{"pass": 1}, fail=1))
        self.tree.probe("M/A/q")
        code, data = self.tree.json()
        self.assertEqual((code, data["ok"]), (0, True))

    def test_modes_exclude_each_other(self):
        self.assertEqual(self.tree.conform("--ratchet", "--gate")[0], 2)
        self.assertEqual(self.tree.conform("--ratchet", "--selftest")[0], 2)
        self.assertEqual(self.tree.conform("--no-such-option")[0], 2)
        self.assertEqual(self.tree.conform("stray")[0], 2)

    def test_results_from_elsewhere_are_judged_but_never_recorded(self):
        self.tree.probe("M/A/p")
        elsewhere = self.tree.path("elsewhere")
        os.rename(self.tree.results, elsewhere)
        before = self.tree.files()
        self.assertEqual(self.tree.conform()[0], 1)
        self.assertEqual(self.tree.listed(), [])
        os.remove(self.tree.path(*judge.PASSING_FILES[PUBLIC]))
        os.remove(self.tree.path(*judge.STATUS_FILE))
        code, out = self.tree.conform("--results", elsewhere)
        self.assertEqual(code, 0, out)
        self.assertEqual(self.tree.files(), before)
        for missing in (self.tree.path("none"), self.tree.source("M/A/p")):
            code, out = self.tree.conform("--results", missing)
            self.assertEqual(code, 2, out)
            self.assertIn("results directory", out)

    @unittest.skipIf(os.geteuid() == 0, "the superuser writes everywhere")
    def test_a_tree_that_cannot_be_written_is_an_error_not_a_crash(self):
        self.tree.probe("M/A/p")
        conformance = self.tree.path("conformance")
        os.chmod(conformance, 0o555)
        try:
            code, out = self.tree.conform()
            self.assertEqual(code, 2, out)
            self.assertIn("cannot be read or written", out)
            self.assertEqual(self.tree.conform("--no-write")[0], 0)
        finally:
            os.chmod(conformance, 0o755)

    def command(self):
        """tools/conform loaded as a module."""
        import importlib.machinery
        import importlib.util
        loader = importlib.machinery.SourceFileLoader("conform_command", CONFORM)
        command = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_command", loader))
        loader.exec_module(command)
        return command

    def test_the_tests_run_with_bounded_memory(self):
        command = self.command()
        self.assertLessEqual(command.SELFTEST_MEMORY, 4 * 1024 ** 3)
        show = "import resource; print(resource.getrlimit(resource.RLIMIT_AS)[0])"
        proc = subprocess.run([sys.executable, "-c", show], text=True, capture_output=True, preexec_fn=command.limit_memory)
        self.assertEqual(proc.stdout.strip(), str(command.SELFTEST_MEMORY))
        proc = subprocess.run([sys.executable, "-c", "bytearray(%d)" % (command.SELFTEST_MEMORY + 1)], text=True, capture_output=True, preexec_fn=command.limit_memory)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("MemoryError", proc.stderr)
        calls = []
        real = command.subprocess.run
        command.subprocess.run = lambda *args, **options: calls.append(options) or subprocess.CompletedProcess(args, 0)
        try:
            # The serial run (NASHI_CONFORM_SERIAL); SelftestAtOnce holds the runs made at once to the same cap.
            with unittest.mock.patch.dict(os.environ, {command.SERIAL: "1"}):
                self.assertEqual(command.selftest(), 0)
        finally:
            command.subprocess.run = real
        self.assertIs(calls[0]["preexec_fn"], command.limit_memory)

    def test_the_tests_never_build_or_run_the_probes_of_the_tree(self):
        """Each of the three test runs is told that it is under test, which is what makes the
        runner refuse tools/build (conformance/ProbeKit/Linux/README.md)."""
        command = self.command()
        calls = []
        real = command.subprocess.run
        command.subprocess.run = lambda argv, **options: calls.append((argv, options)) or subprocess.CompletedProcess(argv, 0)
        try:
            with unittest.mock.patch.dict(os.environ, {command.SERIAL: "1"}):
                self.assertEqual(command.selftest(), 0)
        finally:
            command.subprocess.run = real
        self.assertEqual(command.runner.SELFTEST, "NASHI_CONFORM_SELFTEST")
        self.assertEqual([options["env"].get("NASHI_CONFORM_SELFTEST") for _, options in calls], ["1", "1", "1"])
        self.assertEqual(calls[0][0][calls[0][0].index("-s") + 1], HERE)
        self.assertEqual(calls[1][0][calls[1][0].index("-s") + 1], os.path.dirname(command.runner.__file__))

    def ratchet_of_the_real_tree(self, selftest, stop=None):
        """`tools/conform --ratchet --json` as `make check` runs it on the tree it belongs to,
        with the tests, the runner, the judge, and the verification replaced by stand-ins that
        note what they were asked. Returns the exit status, both outputs, and the notes. The
        tree lists areas for the Nashi target (conformance/TARGET_AREAS.txt), so its run is that
        of two runners, one for each build; the stand-in is put in the place of both kinds."""
        import contextlib
        import io
        command = self.command()
        calls = []
        repository = os.path.dirname(os.path.dirname(HERE))

        class Session:
            results = os.path.join(self.directory.name, "results of the run")
            left_out = frozenset()

            def close(self):
                calls.append(("close",))

        class Runner:
            other = None
            wrote = frozenset()

            def __init__(self, *arguments, **options):
                calls.append(("runner", arguments, options))

            def run(self, **options):
                calls.append(("run", options))
                if stop is not None:
                    raise command.runner.Stop(*stop)
                return Session()

        class Verification:
            def ok(self):
                return True

            def as_json(self):
                return {"ok": True}

        def judging(root, **options):
            calls.append(("judge", root, options["mode"], options["results_dir"]))
            return judge.Report()

        def verifying(root, results, strict):
            calls.append(("verify", root, results, strict))
            return Verification()

        def testing():
            calls.append(("selftest",))
            return selftest

        saved = judge.run, command.runner.Runner, command.verify.run, sys.argv
        judge.run, command.runner.Runner, command.verify.run, command.selftest = judging, Runner, verifying, testing
        command.AreaRunner = Runner
        sys.argv = ["conform", "--ratchet", "--json"]
        out, errors = io.StringIO(), io.StringIO()
        try:
            with contextlib.redirect_stdout(out), contextlib.redirect_stderr(errors):
                status = command.main()
        finally:
            judge.run, command.runner.Runner, command.verify.run, sys.argv = saved
        self.assertEqual(repository, os.path.dirname(os.path.dirname(os.path.abspath(CONFORM))))
        return status, out.getvalue(), errors.getvalue(), calls, repository, Session.results

    def test_the_ratchet_of_the_real_tree_trusts_no_verdict_while_the_tests_fail(self):
        for outcome in (1, 5):
            status, out, errors, calls, _, _ = self.ratchet_of_the_real_tree(outcome)
            self.assertEqual(status, 1, errors)
            # Nothing was built, run, judged, or verified.
            self.assertEqual(calls, [("selftest",)])
            self.assertEqual(out, "")
            self.assertEqual(errors, "conform: the comparator's own tests fail, so its verdicts cannot be trusted\n")
        status, out, errors, calls, repository, results = self.ratchet_of_the_real_tree(0)
        self.assertEqual((status, errors), (0, ""))
        self.assertEqual([call for call in calls if call[0] == "judge"], [("judge", repository, "ratchet", results)])
        self.assertEqual(json.loads(out)["ok"], True)

    def test_the_ratchet_of_the_real_tree_builds_and_runs_the_probes_once(self):
        """`make check` pays for one build and one run of every probe: after the tests, through
        the real gateway, for the ratchet and the verification of the judges together."""
        status, out, errors, calls, repository, results = self.ratchet_of_the_real_tree(0)
        self.assertEqual((status, errors), (0, ""))
        listed = self.command().read_target_areas(repository)
        run = ("run", {"prefix": None, "kinds": (judge.PUBLIC, judge.HOLDOUT), "timeout": 10.0})
        # No stand-in is handed over: these are the runners that ask tools/build. A
        # tree that lists areas has one for each build, the toolchain's first, and each runs once.
        runs = [("runner", (repository, listed, False), {}), ("runner", (repository, listed, True), {}), run, run] if listed \
            else [("runner", (repository,), {}), run]
        self.assertEqual(calls, [("selftest",)] + runs + [
            ("judge", repository, "ratchet", results),
            ("verify", repository, results, False),
        ] + [("close",)] * (2 if listed else 1))
        document = json.loads(out)
        self.assertEqual((document["ok"], document["mode"], document["verification"]), (True, "ratchet", {"ok": True}))

    def test_a_run_of_the_real_tree_that_stops_says_why_and_judges_nothing(self):
        """Exit code 3 is a verdict on no probe, and the reason the runner gave is on standard
        error: with it thrown away, a failure of `make check` could not be told from a failing
        probe or named (R54)."""
        reason = "tools/build did not answer"
        status, out, errors, calls, repository, _ = self.ratchet_of_the_real_tree(0, stop=(3, reason))
        self.assertEqual((status, out, errors), (3, "", "conform: %s\n" % reason))
        # The first run stops: with two runners, the second is made and never runs.
        self.assertIn([call[0] for call in calls], (["selftest", "runner", "run"], ["selftest", "runner", "runner", "run"]))
        self.assertEqual(len([call for call in calls if call[0] == "runner"]), 2 if self.command().read_target_areas(repository) else 1)


class Holdout(Case):
    def setUp(self):
        super().setUp()
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/" + SECRET, HOLDOUT, golden="secret-golden", actual="secret-actual")

    def test_the_holdout_is_judged_only_on_request(self):
        code, data = self.tree.json()
        self.assertEqual(code, 0)
        self.assertNotIn("holdout", data["areas"]["M/A"])
        code, data = self.tree.json("--holdout")
        self.assertEqual(code, 1)
        self.assertEqual(data["areas"]["M/A"]["holdout"]["fail"], 1)

    def test_holdout_names_and_values_are_never_printed(self):
        self.tree.listing(HOLDOUT, ["M/A/" + SECRET])
        for args in (["--holdout"], ["--holdout", "--verbose"], ["--holdout", "--json"], ["--ratchet"], ["--ratchet", "--json"],
                     list(GATE), list(GATE) + ["--json"], list(GATE) + ["--verbose"]):
            code, out = self.tree.conform(*args)
            self.assertEqual(code, 1, args)
            self.assertNotIn(SECRET, out, args)
            self.assertNotIn("secret-", out, args)
            self.assertIn("M/A", out, args)
        self.assertEqual(self.tree.conform("--holdout")[0], 1)
        self.assertNotIn(SECRET, self.tree.read(*judge.STATUS_FILE))
        self.assertNotIn(SECRET, self.tree.read(*judge.PASSING_FILES[PUBLIC]))

    def test_a_deleted_listed_holdout_probe_is_reported_by_area_only(self):
        self.tree.listing(HOLDOUT, ["M/A/" + SECRET])
        os.remove(self.tree.source("M/A/" + SECRET, HOLDOUT))
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 1)
        self.assertIn("RATCHET a holdout probe of M/A", out)
        self.assertNotIn(SECRET, out)
        code, out = self.tree.conform("--record", "--holdout")
        self.assertEqual(code, 1, out)
        self.assertNotIn(SECRET, out)
        self.assertEqual(self.tree.listed(HOLDOUT), ["M/A/" + SECRET])

    def test_holdout_goldens_and_results_are_kept_apart(self):
        self.assertIn(os.path.join("goldens", "_holdout"), self.tree.golden_path("M/A/x", HOLDOUT))
        self.assertIn("_holdout", self.tree.result_path("M/A/x", HOLDOUT))
        self.tree.probe("M/A/h2", HOLDOUT)
        os.makedirs(os.path.dirname(self.tree.golden_path("M/A/h2")), exist_ok=True)
        os.replace(self.tree.golden_path("M/A/h2", HOLDOUT), self.tree.golden_path("M/A/h2"))
        report = judge.run(self.tree.root, holdout=True, write=False)
        self.assertEqual([e["result"] for e in report.entries if e["id"] == "M/A/h2"], ["NO_GOLDEN"])
        self.tree.probe("M/A/h3", HOLDOUT)
        os.replace(self.tree.result_path("M/A/h3", HOLDOUT), self.tree.result_path("M/A/h3"))
        report = judge.run(self.tree.root, holdout=True, write=False)
        self.assertEqual([e["result"] for e in report.entries if e["id"] == "M/A/h3"], ["FAIL"])

    def test_overfitting_is_reported(self):
        with tempfile.TemporaryDirectory() as directory:
            tree = Tree(directory)
            for index in range(10):
                tree.probe("M/A/p%d" % index)
                tree.probe("M/A/h%d" % index, HOLDOUT, actual=1 if index < 8 else 2)
                tree.probe("M/B/p%d" % index, actual=1 if index < 9 else 2)
                tree.probe("M/B/h%d" % index, HOLDOUT, actual=1 if index < 8 else 2)
            code, data = tree.json("--holdout")
            self.assertEqual(code, 1)
            self.assertEqual(data["overfit"], ["M/A"])
            self.assertIn("OVERFIT M/A", tree.conform("--holdout")[1])
            self.assertNotIn("OVERFIT", tree.conform()[1])

    def test_overfitting_alone_fails_a_run(self):
        with tempfile.TemporaryDirectory() as directory:
            tree = Tree(directory)
            tree.probe("M/A/p")
            tree.probe("M/A/q", actual=2)
            tree.probe("M/A/h", HOLDOUT)
            tree.quarantine("M/A/q")
            self.assertEqual(tree.conform("--holdout")[0], 0)
            report = judge.run(tree.root, holdout=True, write=False)
            report.overfit.append("M/A")
            self.assertFalse(report.ok())

    def test_the_limit_is_ten_points_over_the_judged_probes(self):
        counts = lambda passed, total, quarantined=0: dict(judge.empty_counts(), total=total + quarantined, quarantined=quarantined, **{"pass": passed})
        self.assertFalse(judge.rates_diverge(counts(10, 10), counts(9, 10)))
        self.assertFalse(judge.rates_diverge(counts(9, 10), counts(10, 10)))
        self.assertTrue(judge.rates_diverge(counts(100, 100), counts(89, 100)))
        self.assertTrue(judge.rates_diverge(counts(89, 100), counts(100, 100)))
        self.assertFalse(judge.rates_diverge(counts(1, 3), counts(13, 30)))
        self.assertTrue(judge.rates_diverge(counts(1, 3), counts(13, 29)))
        self.assertFalse(judge.rates_diverge(counts(9, 10, quarantined=5), counts(10, 10)))
        self.assertTrue(judge.rates_diverge(counts(8, 10, quarantined=5), counts(10, 10)))
        self.assertFalse(judge.rates_diverge(counts(0, 0, quarantined=5), counts(0, 10)))
        self.assertFalse(judge.rates_diverge(counts(0, 10), counts(0, 0)))


class NamedGaps(Case):
    """The overfit rule's second difference (PROMPT.md §7.4, ADR-0339)."""

    def rates(self, public_failing, holdout_failing=0, total=10):
        for index in range(total):
            self.tree.probe("M/A/p%d" % index, actual=2 if index < public_failing else 1)
            self.tree.probe("M/A/h%d" % index, HOLDOUT, actual=2 if index < holdout_failing else 1)

    def gaps(self, *names, path=("docs", "known-gaps", "M", "A.md")):
        self.tree.write(self.tree.path(*path), "".join("- `%s` waits.\n" % name for name in names))

    def overfit(self):
        report = judge.run(self.tree.root, holdout=True, write=False)
        self.assertEqual(report.ok(), False)  # a failing probe fails a run by itself
        return report.overfit

    def test_a_public_rate_above_the_holdouts_fails_with_and_without_named_gaps(self):
        self.rates(1, holdout_failing=5)
        self.assertEqual(self.overfit(), ["M/A"])
        self.gaps("p0")
        self.assertEqual(self.overfit(), ["M/A"])

    def test_a_lower_public_rate_passes_by_its_named_gaps(self):
        self.rates(3)
        self.gaps("p0", "M/A/p1", "p2")
        self.assertEqual(self.overfit(), [])
        code, data = self.tree.json("--holdout")
        self.assertEqual((code, data["overfit"], data["areas"]["M/A"]["public"]["total"]), (1, [], 10))
        out = self.tree.conform("--holdout")[1]
        self.assertNotIn("OVERFIT", out)
        self.assertIn("M/A: public 7/10 PASS (3 FAIL); holdout 10/10 PASS\n", out)
        gate = self.tree.conform(*GATE)[1]
        self.assertIn("GATE M/A: 3 public and 0 holdout probes do not pass", gate)
        self.assertNotIn("differ", gate)

    def test_a_lower_public_rate_no_gap_explains_fails(self):
        self.rates(3)
        self.assertEqual(self.overfit(), ["M/A"])
        self.assertIn("OVERFIT M/A: the public and holdout pass rates differ by more than 10 points\n",
                      self.tree.conform("--holdout")[1])
        self.assertIn("GATE M/A: the public and holdout pass rates differ", self.tree.conform(*GATE)[1])

    def test_gaps_that_explain_only_in_part_fail(self):
        self.rates(5)
        self.gaps("p0")
        self.assertEqual(self.overfit(), ["M/A"])

    def test_a_passing_quarantined_or_holdout_probe_that_is_named_changes_nothing(self):
        self.rates(3, holdout_failing=0)
        self.tree.probe("M/A/q", actual=2)
        self.tree.quarantine("M/A/q")
        self.gaps("p9", "p8", "p7", "q", "h0", "h1", "h2")
        self.assertEqual(self.overfit(), ["M/A"])

    def test_an_entry_of_the_shared_file_counts_only_for_its_area(self):
        self.rates(2)
        shared = ("docs", "known-gaps.md")
        self.gaps("p0", "p1", path=shared)
        self.assertEqual(self.overfit(), ["M/A"])
        self.gaps("M/A: p0 p1", path=shared)
        self.assertEqual(self.overfit(), [])
        self.gaps("M/A/p0", "M/A/p1", path=shared)
        self.assertEqual(self.overfit(), [])
        self.gaps("M/B/p0", "M/B/p1", path=shared)
        self.assertEqual(self.overfit(), ["M/A"])

    def test_the_first_difference_stands_where_no_judged_public_probe_is_left(self):
        self.rates(3, total=3)
        self.gaps("p0", "p1", "p2")
        self.assertEqual(self.overfit(), ["M/A"])

    def test_a_gaps_file_that_cannot_be_trusted_stops_a_run_with_the_holdout(self):
        self.rates(0)
        path = self.tree.path("docs", "known-gaps", "M", "A.md")

        def stopped():
            self.unusable("cannot be read as a file of known gaps", ("--holdout",), GATE)
            self.assertEqual(self.tree.conform()[0], 0)

        os.makedirs(path)
        stopped()
        os.rmdir(path)
        for make in (lambda: os.mkfifo(path), lambda: os.symlink("nowhere", path)):
            make()
            stopped()
            os.remove(path)
        with open(path, "wb") as f:
            f.write(b"\xff")
        stopped()
        os.remove(path)
        self.tree.write(self.tree.path("docs", "known-gaps", "M", "a.md"), "")
        stopped()

    def test_no_verdict_changes_where_the_public_rate_is_not_the_lower(self):
        counts = lambda passed, total: dict(judge.empty_counts(), total=total, **{"pass": passed})
        changed = 0
        for n2 in range(13):
            for p2 in range(n2 + 1):
                held = counts(p2, n2)
                for n1 in range(31):
                    for p1 in range(n1 + 1):
                        public = counts(p1, n1)
                        first = judge.rates_diverge(public, held)
                        for named in range(n1 - p1 + 1):
                            fails = judge.overfit(public, held, named)
                            if fails != first:
                                changed += 1
                                self.assertTrue(first and p1 * n2 < p2 * n1, (p1, n1, p2, n2, named))
        self.assertGreater(changed, 0)

    def test_a_landing_seals_which_difference_exceeded(self):
        self.rates(3)
        self.gaps("p0", "p1", "p2")
        changed = runpy.run_path(CONFORM)["changed"]
        session = SimpleNamespace(results=self.tree.results, close=lambda: None)

        def run(landing, code):
            before = self.tree.files()
            out = io.StringIO()
            args = SimpleNamespace(changed="M", smoke=None, area="M/A")
            with unittest.mock.patch.dict(os.environ, {"NASHI_LANDING_HOLDOUT_REPORT": landing}), \
                    unittest.mock.patch.dict(changed.__globals__, {"run_probes": lambda *args: (session, None)}), \
                    redirect_stdout(out):
                self.assertEqual(changed(args, self.tree.root), code)
            self.assertNotIn("holdout-names", out.getvalue())
            written = {name: data for name, data in self.tree.files().items() if name not in before}
            self.assertTrue(all(name.startswith("conformance/holdout/.holdout-names-overfit-") for name in written), written)
            return out.getvalue(), list(written.values())

        self.assertEqual(run("0", 0)[1], [])
        passed, sealed = run("1", 0)
        self.assertEqual(sealed, [b"M/A: public 7/10, 3 named gaps, holdout 10/10; only the first difference exceeds\n"])
        self.assertNotIn("OVERFIT", passed)
        self.gaps("p0")
        self.assertEqual(run("1", 1)[1], [b"M/A: public 7/10, 1 named gaps, holdout 10/10; both differences exceed\n"])


class Recording(Case):
    def test_passing_probes_are_listed_sorted(self):
        for probe_id, actual in (("M/B/z", 1), ("M/A/b", 1), ("M/A/a", 1), ("M/A/fails", 2)):
            self.tree.probe(probe_id, actual=actual)
        self.tree.probe("M/A/nogolden", golden=None)
        self.tree.probe("M/A/trap", status="trap")
        self.tree.conform()
        self.assertEqual(self.tree.read("conformance", "PASSING.txt"), "M/A/a\nM/A/b\nM/B/z\n")

    def test_a_listed_probe_that_fails_stays_listed(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q")
        self.tree.conform()
        self.tree.probe("M/A/q", actual=2)
        code, out = self.tree.conform()
        self.assertEqual(code, 1)
        self.assertIn("RATCHET M/A/q", out)
        self.assertEqual(self.tree.listed(), ["M/A/p", "M/A/q"])

    def test_a_run_that_overlaps_another_keeps_the_counts_the_other_wrote(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/B/p")
        self.tree.probe("M/C/p", actual=2)
        self.tree.conform("--filter", "M/C")
        self.tree.probe("M/C/p")
        real, done = judge.judge_probe, []

        def judge_while_another_run_finishes(*args):
            # The other runs start and finish after this one has read the tree and before it writes.
            if not done:
                done.append(True)
                self.assertEqual(self.tree.conform("--filter", "M/B")[0], 0)
                self.assertEqual(self.tree.conform("--filter", "M/C")[0], 0)
            return real(*args)

        judge.judge_probe = judge_while_another_run_finishes
        try:
            report = judge.run(self.tree.root, prefix="M/A")
        finally:
            judge.judge_probe = real
        self.assertTrue(done and report.ok())
        one = dict(ZERO, total=1, **{"pass": 1})
        areas = self.tree.status()["modules"]["M"]["areas"]
        self.assertEqual(areas, {"A": {"public": one}, "B": {"public": one}, "C": {"public": one}})
        self.assertEqual(self.tree.listed(), ["M/A/p", "M/B/p", "M/C/p"])
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)

    def test_a_filtered_run_keeps_the_rest_of_the_list(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/B/p")
        self.tree.listing(PUBLIC, ["M/C/old"])
        self.tree.conform("--filter", "M/A")
        self.assertEqual(self.tree.listed(), ["M/A/p", "M/C/old"])

    def test_a_quarantined_probe_leaves_the_list(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q")
        self.tree.conform()
        self.tree.quarantine("M/A/q")
        self.assertEqual(self.tree.conform()[0], 0)
        self.assertEqual(self.tree.listed(), ["M/A/p"])

    def test_holdout_probes_are_listed_apart(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/" + SECRET, HOLDOUT)
        self.tree.conform()
        self.assertIsNone(self.tree.listed(HOLDOUT))
        self.tree.conform("--holdout")
        self.assertEqual(self.tree.listed(), ["M/A/p"])
        self.assertEqual(self.tree.listed(HOLDOUT), ["M/A/" + SECRET])
        self.assertNotIn(SECRET, self.tree.read("conformance", "STATUS.json"))

    def test_a_partial_run_replaces_only_what_it_judged(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/p2")
        self.tree.probe("M/B/p")
        self.tree.probe("M/A/h", HOLDOUT)
        self.tree.conform("--holdout")
        before = self.tree.status()
        self.tree.probe("M/A/p", actual=2)
        self.tree.probe("M/B/p", actual=2)
        self.tree.probe("M/A/h", HOLDOUT, actual=2)
        self.tree.conform("--filter", "M/A")
        after = self.tree.status()
        self.assertEqual(after["modules"]["M"]["areas"]["A"]["public"]["fail"], 1)
        self.assertEqual(after["modules"]["M"]["areas"]["A"]["holdout"], before["modules"]["M"]["areas"]["A"]["holdout"])
        self.assertEqual(after["modules"]["M"]["areas"]["B"], before["modules"]["M"]["areas"]["B"])
        self.assertEqual(after["modules"]["M"]["pass"], 2)
        self.assertEqual(after["modules"]["M"]["holdout"]["pass"], 1)
        self.tree.conform("--filter", "M/A/p")
        self.assertEqual(self.tree.status(), after)
        self.tree.conform("--filter", "M", "--holdout")
        self.assertEqual(self.tree.status()["modules"]["M"]["areas"]["B"]["public"]["fail"], 1)
        self.assertEqual(self.tree.status()["holdout_total"]["fail"], 1)

    def test_holdout_counts_do_not_outlive_a_change_of_the_holdout(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/h", HOLDOUT)
        self.tree.probe("M/B/p")
        self.tree.probe("M/B/h", HOLDOUT)
        self.tree.conform("--holdout")
        self.tree.quarantine("M/A/h", "M/B/h")
        os.remove(self.tree.source("M/A/h", HOLDOUT))
        self.tree.conform()
        areas = self.tree.status()["modules"]["M"]["areas"]
        self.assertEqual(sorted(areas["A"]), ["public"])
        self.assertEqual(sorted(areas["B"]), ["holdout", "public"])
        self.assertEqual(self.tree.status()["holdout_total"]["total"], 1)

    def test_an_area_without_probes_leaves_the_status(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/B/p")
        self.tree.conform()
        self.tree.quarantine("M/B/p")
        os.remove(self.tree.source("M/B/p"))
        self.tree.conform()
        self.assertEqual(sorted(self.tree.status()["modules"]["M"]["areas"]), ["A"])
        self.assertEqual(self.tree.status()["total"]["total"], 1)

    def test_the_status_is_stable(self):
        self.tree.probe("M/A/p")
        self.tree.conform()
        first = self.tree.files()
        self.tree.conform()
        self.assertEqual(self.tree.files(), first)
        self.assertEqual([name for name in os.listdir(self.tree.path("conformance")) if name.startswith(".")], [])

    def test_no_write_ratchet_and_gate_change_nothing(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/h", HOLDOUT)
        before = self.tree.files()
        for args in (["--no-write"], ["--no-write", "--holdout"], ["--ratchet"], list(GATE)):
            self.assertEqual(self.tree.conform(*args)[0], 0, args)
            self.assertEqual(self.tree.files(), before, args)
        self.tree.conform("--holdout")
        after = self.tree.files()
        self.assertNotEqual(after, before)
        self.tree.probe("M/A/new")
        changed = self.tree.files()
        for args in (["--no-write"], ["--no-write", "--holdout"], ["--ratchet"], list(GATE)):
            self.assertEqual(self.tree.conform(*args)[0], 0, args)
            self.assertEqual(self.tree.files(), changed, args)


class Ratchet(Case):
    def setUp(self):
        super().setUp()
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q")
        self.tree.probe("M/A/h", HOLDOUT)
        self.tree.listing(PUBLIC, ["M/A/p", "M/A/q"])
        self.tree.listing(HOLDOUT, ["M/A/h"])

    def test_holds_while_listed_probes_pass(self):
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 0, out)
        self.assertIn("ratchet ok (3 probes listed)", out)

    def moved_probe(self, changed=False, golden=1, actual=1, area="M/A"):
        probe = area + "/" + SECRET
        self.tree.probe(probe, HOLDOUT)
        self.tree.listing(HOLDOUT, ["M/A/h", probe])

        def git(*args):
            subprocess.run(["git", "-C", self.tree.root, *args], check=True, capture_output=True)

        git("init")
        git("add", self.tree.source(probe, HOLDOUT))
        git("-c", "user.name=Test", "-c", "user.email=test@example.test", "commit", "-m", "Original source")
        os.remove(self.tree.source(probe, HOLDOUT))
        os.remove(self.tree.golden_path(probe, HOLDOUT))
        self.tree.probe(probe, golden=golden, actual=actual)
        if changed:
            self.tree.write(self.tree.source(probe), "// different source\n")
            self.tree.document(self.tree.golden_path(probe), probe, records=records(1))
            self.tree.document(self.tree.result_path(probe), probe, status="ok", records=records(1))
        git("add", "--", self.tree.source(probe, HOLDOUT), self.tree.source(probe))
        git("-c", "user.name=Test", "-c", "user.email=test@example.test", "commit", "-m", "Moved source")
        return probe

    def test_unchanged_move_passes_the_ratchet_and_record_transfers_the_line(self):
        probe = self.moved_probe()
        for args in (("--ratchet",), ("--holdout", "--no-write", "--json")):
            code, out = self.tree.conform(*args)
            self.assertEqual(code, 0, out)
            self.assertNotIn(SECRET, out)
            self.assertIn(probe, self.tree.listed(HOLDOUT))
            self.assertNotIn(probe, self.tree.listed())
        code, out = self.tree.conform("--record", "--holdout", "--verbose")
        self.assertEqual(code, 0, out)
        self.assertNotIn(SECRET, out)
        self.assertEqual(self.tree.listed(HOLDOUT), ["M/A/h"])
        self.assertEqual(self.tree.listed(), sorted(["M/A/p", "M/A/q", probe]))
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)

    def test_landing_checks_a_move_in_another_module(self):
        probe = self.moved_probe(area="N/B")
        self.tree.probe("N/B/replacement", HOLDOUT)
        changed = runpy.run_path(CONFORM)["changed"]
        session = SimpleNamespace(results=self.tree.results, close=lambda: None)
        args = SimpleNamespace(changed="M,N", smoke=None, area="M/A")
        out = io.StringIO()
        with unittest.mock.patch.dict(changed.__globals__, {"run_probes": lambda *args: (session, None),
                                                          "regressions": lambda *args: []}), redirect_stdout(out):
            self.assertEqual(changed(args, self.tree.root), 0)
        self.assertIn("conform: N: 1 public and 1 holdout probes run; no listed probe regressed", out.getvalue())
        self.assertIn(probe, self.tree.listed(HOLDOUT))
        self.assertNotIn(probe, self.tree.listed())
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)

        self.tree.probe(probe, actual=2)
        out = io.StringIO()
        with unittest.mock.patch.dict(changed.__globals__, {"run_probes": lambda *args: (session, None),
                                                          "regressions": lambda *args: []}), redirect_stdout(out):
            self.assertEqual(changed(args, self.tree.root), 1)
        self.assertIn("RATCHET a holdout probe of N/B", out.getvalue())
        self.assertNotIn(SECRET, out.getvalue())

    def test_changed_move_fails_even_with_a_new_passing_oracle_golden(self):
        probe = self.moved_probe(changed=True)
        for args in (("--ratchet", "--json"), ("--record", "--holdout", "--verbose")):
            code, out = self.tree.conform(*args)
            self.assertEqual(code, 1, out)
            self.assertNotIn(SECRET, out)
            self.assertIn(probe, self.tree.listed(HOLDOUT))
            self.assertNotIn(probe, self.tree.listed())

    def test_move_without_a_passing_public_comparison_fails(self):
        probe = self.moved_probe(actual=2)
        code, out = self.tree.conform("--record", "--holdout", "--json")
        self.assertEqual(code, 1, out)
        self.assertNotIn(SECRET, out)
        self.assertIn(probe, self.tree.listed(HOLDOUT))
        self.assertNotIn(probe, self.tree.listed())

    def test_move_without_a_public_golden_fails(self):
        probe = self.moved_probe(golden=None)
        code, out = self.tree.conform("--goldens")
        self.assertEqual(code, 1, out)
        self.assertNotIn(SECRET, out)
        self.assertIn("NO_GOLDEN M/A: 1 holdout probe", out.splitlines())
        code, out = self.tree.conform("--record", "--holdout", "--json")
        self.assertEqual(code, 1, out)
        self.assertNotIn(SECRET, out)
        self.assertIn(probe, self.tree.listed(HOLDOUT))
        self.assertNotIn(probe, self.tree.listed())

    def test_public_only_run_excuses_a_quarantined_moved_probe(self):
        probe = self.moved_probe(golden=None)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT]), probe + "\n")
        for args in (("--no-write",), ("--holdout", "--no-write"), ("--ratchet",)):
            code, out = self.tree.conform(*args)
            self.assertEqual(code, 0, out)
            self.assertNotIn(SECRET, out)

    def test_public_only_record_transfers_verified_move(self):
        probe = self.moved_probe()
        code, out = self.tree.conform("--record", "--filter", "M/A")
        self.assertEqual(code, 0, out)
        self.assertNotIn(SECRET, out)
        self.assertEqual(self.tree.listed(HOLDOUT), ["M/A/h"])
        self.assertEqual(self.tree.listed(), sorted(["M/A/p", "M/A/q", probe]))

    def test_serial_comparison_reports_a_pending_move_only_by_area(self):
        from test_retract import load_conform
        command = load_conform()
        probe = self.moved_probe()
        self.tree.write(self.tree.path("conformance", "TARGET_AREAS.txt"), "M/A\n")

        def run(*args, **kwargs):
            actual = 1 if os.environ.get(command.runner.SERIAL) else 2
            self.tree.document(self.tree.result_path(probe), probe, status="ok", records=records(actual))
            return SimpleNamespace(results=self.tree.results, left_out=(), close=lambda: None), None

        out = io.StringIO()
        with unittest.mock.patch.object(command, "run_probes", side_effect=run), \
                unittest.mock.patch.dict(os.environ), redirect_stdout(out):
            self.assertEqual(command.same_as_serial(SimpleNamespace(), self.tree.root), 1)
        self.assertIn("DIFFERS 1 holdout probe of M/A", out.getvalue().splitlines())
        self.assertNotIn(SECRET, out.getvalue())

    def test_every_way_of_not_passing_violates_it(self):
        for change in (dict(actual=2), dict(golden=None), dict(status="trap"), dict(actual=None), dict(status="crash"), dict(source_sha256="0" * 64)):
            self.tree.probe("M/A/q", **change)
            code, out = self.tree.conform("--ratchet")
            self.assertEqual(code, 1, change)
            self.assertIn("RATCHET M/A/q", out)
            self.assertNotIn("RATCHET M/A/p", out)
            self.assertIn("ratchet violated", out)
        self.tree.probe("M/A/q")
        self.tree.write(self.tree.source("M/A/q"), "// a broken probe\n")
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 1)
        self.assertIn("RATCHET M/A/q is listed in PASSING.txt and is now NO_GOLDEN", out)

    def test_deleting_a_listed_probe_violates_it(self):
        os.remove(self.tree.source("M/A/q"))
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 1)
        self.assertIn("RATCHET M/A/q is listed in PASSING.txt and is now MISSING", out)
        self.assertEqual(self.tree.conform()[0], 1)
        self.assertEqual(self.tree.listed(), ["M/A/p", "M/A/q"])

    def test_a_quarantined_listed_probe_does_not(self):
        self.tree.probe("M/A/q", actual=2)
        self.tree.quarantine("M/A/q")
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)
        os.remove(self.tree.source("M/A/q"))
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)

    def test_an_unlisted_failure_does_not(self):
        self.tree.probe("M/A/new", actual=2)
        self.tree.probe("M/B/h", HOLDOUT, actual=2)
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)

    def test_the_holdout_list_is_always_checked(self):
        self.tree.probe("M/A/h", HOLDOUT, actual=2)
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 1)
        self.assertIn("RATCHET a holdout probe of M/A", out)

    def test_changed_writes_sealed_ratchet_ids_only_for_landing(self):
        hidden = f"M/A/{SECRET}"
        self.tree.probe(hidden, HOLDOUT, actual=2)
        self.tree.listing(HOLDOUT, ["M/A/h", hidden])
        self.tree.probe("M/A/unlisted", HOLDOUT, actual=2)
        self.tree.probe("M/A/q", actual=2)
        changed = runpy.run_path(CONFORM)["changed"]
        session = SimpleNamespace(results=self.tree.results, close=lambda: None)
        marker = "RATCHET a holdout probe of M/A that passed no longer passes"

        def run(landing):
            out = io.StringIO()
            args = SimpleNamespace(changed="M", smoke=None, area="M/A")
            with unittest.mock.patch.dict(os.environ, {"NASHI_LANDING_HOLDOUT_REPORT": landing}), \
                    unittest.mock.patch.dict(changed.__globals__, {"run_probes": lambda *args: (session, None)}), \
                    redirect_stdout(out):
                self.assertEqual(changed(args, self.tree.root), 1)
            text = out.getvalue()
            self.assertNotIn(SECRET, text)
            self.assertIn("RATCHET M/A/q is listed in PASSING.txt", text)
            line, = [line for line in text.splitlines() if line.startswith(marker)]
            return line

        before = self.tree.files()
        self.assertEqual(run("0"), marker)
        self.assertEqual(self.tree.files(), before)
        first = run("1").removeprefix(marker + "; report: ")
        self.assertRegex(first, r"^conformance/holdout/\.holdout-names-landing-[A-Za-z0-9_-]+\.txt$")
        self.assertEqual(self.tree.read(first), f"{hidden}\n")

        # A later check with a different failure in the same area gets a fresh report.
        self.tree.probe(hidden, HOLDOUT)
        self.tree.probe("M/A/h", HOLDOUT, actual=2)
        second = run("1").removeprefix(marker + "; report: ")
        self.assertNotEqual(first, second)
        self.assertEqual(self.tree.read(second), "M/A/h\n")
        self.assertEqual(self.tree.read(first), f"{hidden}\n")

    def test_changed_records_the_run_of_each_probe_in_the_format_of_failure_origin(self):
        self.tree.probe("M/A/q", actual=2)
        self.tree.probe("M/A/h", HOLDOUT)
        record = os.path.join(self.tree.root, ".build/conform/conformance/holdout/probe-times.jsonl")
        namespace = runpy.run_path(CONFORM)
        session = SimpleNamespace(results=self.tree.results, close=lambda: None,
                                  times={(False, "M/A/q"): 9001})
        args = SimpleNamespace(changed="M", smoke=None, area=None, timeout=10)  # limit: input, recorded back in milliseconds
        changed = namespace["changed"]
        for asked in ("0", "1"):
            with unittest.mock.patch.dict(os.environ, {"NASHI_PROBE_TIMES": asked, "NASHI_LANDING_HOLDOUT_REPORT": "0"}), \
                    unittest.mock.patch.dict(changed.__globals__, {"run_probes": lambda *args: (session, None)}), \
                    redirect_stdout(io.StringIO()):
                changed(args, self.tree.root)
            self.assertEqual(os.path.exists(record), asked == "1")
        with open(record, encoding="utf-8") as f:
            rows = sorted((json.loads(line) for line in f), key=lambda row: row["id"])
        shared = dict(version=1, limit_ms=10000, timed_out=False)
        self.assertEqual([row for row in rows if row["id"] != "M/A/p"], [dict(shared, set="holdout", id="M/A/h", result="PASS", ratchet=False, counted_ms=None),
                                dict(shared, set="public", id="M/A/q", result="FAIL", ratchet=True, counted_ms=9001)])

    def test_a_landing_records_its_runs_only_when_a_listed_probe_ran_out_of_its_time(self):
        self.tree.probe("M/A/q", actual=2)
        record = os.path.join(self.tree.root, ".build/conform/conformance/holdout/probe-times.jsonl")
        changed = runpy.run_path(CONFORM)["changed"]
        session = SimpleNamespace(results=self.tree.results, close=lambda: None)
        args = SimpleNamespace(changed="M", smoke=None, area=None)

        def run():
            with unittest.mock.patch.dict(os.environ, {"NASHI_PROBE_TIMES": "0", "NASHI_LANDING_HOLDOUT_REPORT": "1"}), \
                    unittest.mock.patch.dict(changed.__globals__, {"run_probes": lambda *args: (session, None)}), \
                    redirect_stdout(io.StringIO()):
                changed(args, self.tree.root)

        run()
        self.assertFalse(os.path.exists(record))
        judge_run = changed.__globals__["judge"].run

        def timed_out(*given, **options):
            report = judge_run(*given, **options)
            violated = {violation["id"] for violation in report.ratchet}
            for violation in [*report.ratchet, *(entry for entry in report.entries if entry["id"] in violated)]:
                violation["details"] = [changed.__globals__["judge"].TIMED_OUT + "of its limit"]
            return report

        with unittest.mock.patch.object(changed.__globals__["judge"], "run", timed_out):
            run()
        with open(record, encoding="utf-8") as f:
            self.assertIn(("M/A/q", True), [(row["id"], row["timed_out"]) for row in map(json.loads, f)])

    def test_the_record_names_a_violation_that_has_no_entry(self):
        self.tree.probe("M/A/q")
        self.tree.listing(PUBLIC, ["M/A/gone", "M/A/q"])
        changed = runpy.run_path(CONFORM)["changed"]
        session = SimpleNamespace(results=self.tree.results, close=lambda: None)
        args = SimpleNamespace(changed="M", smoke=None, area=None)
        with unittest.mock.patch.dict(os.environ, {"NASHI_PROBE_TIMES": "1", "NASHI_LANDING_HOLDOUT_REPORT": "0"}), \
                unittest.mock.patch.dict(changed.__globals__, {"run_probes": lambda *args: (session, None)}), \
                redirect_stdout(io.StringIO()):
            self.assertEqual(changed(args, self.tree.root), 1)
        with open(os.path.join(self.tree.root, ".build/conform/conformance/holdout/probe-times.jsonl"), encoding="utf-8") as f:
            self.assertEqual([(row["id"], row["result"], row["ratchet"], row["counted_ms"]) for row in map(json.loads, f)
                              if row["id"] in ("M/A/gone", "M/A/q")],
                             [("M/A/q", "PASS", False, None), ("M/A/gone", "MISSING", True, None)])

    def test_alone_runs_and_records_each_listed_probe_by_itself(self):
        self.tree.probe("M/A/q", actual=2)
        self.tree.probe("M/A/h", HOLDOUT)
        record = os.path.join(self.tree.root, ".build/conform/conformance/holdout/probe-times.jsonl")
        alone = runpy.run_path(CONFORM)["alone"]
        listed = os.path.join(self.tree.root, "alone.txt")
        session = SimpleNamespace(results=self.tree.results, close=lambda: None)
        asked = []

        def run_probes(root, args, *rest):
            asked.append((args.filter, args.holdout))
            return session, None

        def run(text):
            with open(listed, "w", encoding="utf-8") as f:
                f.write(text)
            with unittest.mock.patch.dict(alone.__globals__, {"run_probes": run_probes}), redirect_stdout(io.StringIO()) as out:
                self.assertEqual(alone(SimpleNamespace(alone=listed, timeout=10), self.tree.root), 0)  # limit: input, only recorded
            return out.getvalue()

        self.assertEqual(run("M/A/q\nM/A/h\n"), "conform: ran 2 probes alone\n")
        self.assertEqual(asked, [("M/A/q", True), ("M/A/h", True)])
        with open(record, encoding="utf-8") as f:
            self.assertEqual([(row["id"], row["result"]) for row in map(json.loads, f)], [("M/A/q", "FAIL"), ("M/A/h", "PASS")])
        for text in ("", "M/A\n"):
            with self.subTest(text=text), self.assertRaises(alone.__globals__["judge"].ConformError):
                run(text)

    def test_a_plain_run_reports_violations_in_its_scope(self):
        self.tree.probe("M/B/p")
        self.tree.probe("M/A/q", actual=2)
        code, data = self.tree.json()
        self.assertEqual([v["id"] for v in data["ratchet"]["probes"]], ["M/A/q"])
        code, data = self.tree.json("--filter", "M/B")
        self.assertEqual((code, data["ratchet"]["probes"]), (0, []))

    def test_the_ratchet_takes_no_filter(self):
        self.assertEqual(self.tree.conform("--ratchet", "--filter", "M/A")[0], 2)

    def test_the_ratchet_writes_nothing_and_ignores_unlisted_results(self):
        before = self.tree.files()
        self.tree.conform("--ratchet")
        self.assertEqual(self.tree.files(), before)


class Gate(Case):
    """The merge gate (PROMPT.md §4.2, §7.4)."""

    def setUp(self):
        super().setUp()
        for index in range(3):
            self.tree.probe("M/A/p%d" % index)
        self.tree.probe("M/A/h0", HOLDOUT)

    def closed(self, expect):
        code, out = self.tree.conform(*GATE)
        self.assertEqual(code, 1, out)
        self.assertIn(expect, out)
        self.assertIn("gate closed", out)

    def opened(self):
        code, out = self.tree.conform(*GATE)
        self.assertEqual(code, 0, out)
        self.assertIn("gate open", out)

    def test_open(self):
        self.opened()

    def test_needs_the_holdout_and_one_area(self):
        for args in (("--gate", "--filter", "M/A"), ("--gate", "--holdout"), ("--gate",), ("--gate", "--holdout", "--filter", "M"),
                     ("--gate", "--holdout", "--filter", "M/A/p0")):
            code, out = self.tree.conform(*args)
            self.assertEqual(code, 2, args)
            self.assertNotIn("gate open", out)

    def test_closed_for_an_area_without_probes(self):
        code, out = self.tree.conform("--gate", "--holdout", "--filter", "M/Z")
        self.assertEqual(code, 1)
        self.assertIn("M/Z: there is no public probe", out)
        self.assertIn("M/Z: there is no holdout probe", out)
        self.assertIn("gate closed", out)

    def test_closed_without_a_holdout_probe(self):
        os.remove(self.tree.source("M/A/h0", HOLDOUT))
        self.closed("no holdout probe")

    def test_closed_without_a_public_probe(self):
        for index in range(3):
            os.remove(self.tree.source("M/A/p%d" % index))
        self.closed("no public probe")

    def test_probes_of_other_areas_do_not_stand_in(self):
        os.remove(self.tree.source("M/A/h0", HOLDOUT))
        self.tree.probe("M/AB/h", HOLDOUT)
        self.tree.probe("M/B/h", HOLDOUT)
        self.closed("no holdout probe")

    def test_quarantined_probes_exist_and_need_not_pass(self):
        self.tree.probe("M/A/p1", actual=2)
        self.tree.probe("M/A/h1", HOLDOUT, actual=2)
        self.tree.quarantine("M/A/p1", "M/A/h1")
        self.opened()
        self.tree.quarantine("M/A/p0", "M/A/p2", "M/A/h1")
        self.closed("1 public and 0 holdout probes do not pass")

    def test_closed_when_one_side_is_entirely_quarantined(self):
        self.tree.probe("M/A/h1", HOLDOUT)
        self.tree.quarantine("M/A/h0", "M/A/h1")
        self.closed("M/A: no holdout probe was judged")
        self.tree.quarantine("M/A/p0", "M/A/p1", "M/A/p2")
        self.closed("M/A: no public probe was judged")
        self.tree.quarantine("M/A/p0", "M/A/p1", "M/A/p2", "M/A/h0", "M/A/h1")
        code, out = self.tree.conform(*GATE)
        self.assertEqual(code, 1, out)
        self.assertIn("no public probe was judged", out)
        self.assertIn("no holdout probe was judged", out)
        self.tree.quarantine("M/A/h1")
        self.opened()

    def test_closed_by_every_result_but_pass(self):
        for kind, name in ((PUBLIC, "M/A/p1"), (HOLDOUT, "M/A/h0")):
            for change in (dict(actual=2), dict(golden=None), dict(status="trap"), dict(actual=None), dict(status="crash")):
                with tempfile.TemporaryDirectory() as directory:
                    tree = Tree(directory)
                    for index in range(3):
                        tree.probe("M/A/p%d" % index)
                    tree.probe("M/A/h0", HOLDOUT)
                    tree.probe(name, kind, **change)
                    code, out = tree.conform(*GATE)
                    self.assertEqual(code, 1, (kind, change))
                    self.assertIn("%d public and %d holdout probes do not pass" % ((1, 0) if kind == PUBLIC else (0, 1)), out)
                    self.assertIn("gate closed", out)

    def test_failures_in_other_areas_do_not_close_it(self):
        self.tree.probe("M/B/p", actual=2)
        self.tree.probe("M/B/h", HOLDOUT, actual=2)
        self.tree.probe("M/AB/p", actual=2)
        self.opened()

    def test_closed_by_a_ratchet_violation_anywhere(self):
        self.tree.probe("N/Z/p", actual=2)
        self.tree.listing(PUBLIC, ["N/Z/p"])
        self.closed("the ratchet is violated in: N/Z")
        self.tree.listing(PUBLIC, [])
        self.opened()
        self.tree.probe("N/Y/h", HOLDOUT, actual=2)
        self.tree.listing(HOLDOUT, ["N/Y/h"])
        self.closed("the ratchet is violated in: N/Y")
        self.tree.listing(HOLDOUT, ["N/Y/gone"])
        self.closed("the ratchet is violated in: N/Y")

    def test_divergent_rates_close_it(self):
        report = judge.run(self.tree.root, prefix="M/A", holdout=True, mode="gate")
        self.assertEqual(report.gate, [])
        self.assertTrue(report.ok())
        self.tree.probe("M/A/h0", HOLDOUT, actual=2)
        report = judge.run(self.tree.root, prefix="M/A", holdout=True, mode="gate")
        self.assertTrue(any("differ by more than 10 points" in reason for reason in report.gate), report.gate)
        self.assertFalse(report.ok())

    def test_the_gate_judges_the_default_results_and_writes_nothing(self):
        before = self.tree.files()
        self.opened()
        self.assertEqual(self.tree.files(), before)
        shutil.rmtree(self.tree.results)
        self.closed("3 public and 1 holdout probes do not pass")


# Runs selftest() of tools/conform on the directories named in argv, as `tools/conform --selftest`
# runs it on its own, and exits with its status. With SELFTEST_WIDTH set, that many runs at once.
SELFTEST_DRIVER = r"""
import importlib.machinery, importlib.util, json, os, sys
loader = importlib.machinery.SourceFileLoader("conform_selftest_driver", sys.argv[1])
command = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_selftest_driver", loader))
loader.exec_module(command)
directories = tuple(sys.argv[2:])
command.selftest_directories = lambda: directories
if os.environ.get("SELFTEST_WIDTH"):
    command.selftest_width = lambda units: int(os.environ["SELFTEST_WIDTH"])
sys.exit(command.selftest())
"""

# A test module: its one test passes after it has waited for what the test says.
PASSING = """import os, sys, time, unittest
class T(unittest.TestCase):
    def test_it(self):
        %s
        sys.stdout.write("out of %%s\\n" %% os.path.basename(__file__))
        sys.stderr.write("err of %%s\\n" %% os.path.basename(__file__))
"""


class SelftestAtOnce(unittest.TestCase):
    """The comparator's own tests run at once, one test module to a process, and give what the
    serial run (NASHI_CONFORM_SERIAL) gives: the same tests, the same status, the same output
    in the same order, under the same cap and environment."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.top = os.path.realpath(self.tmp.name)
        loader = __import__("importlib.machinery").machinery.SourceFileLoader("conform_at_once", CONFORM)
        import importlib.util
        self.command = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_at_once", loader))
        loader.exec_module(self.command)

    def module(self, directory, name, text):
        path = os.path.join(self.top, directory, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)
        return path

    def selftest(self, *directories, width=None, serial=False, env=None):
        environment = dict(os.environ, **(env or {}))
        environment.pop(self.command.SERIAL, None)
        if serial:
            environment[self.command.SERIAL] = "1"
        if width is not None:
            environment["SELFTEST_WIDTH"] = str(width)
        done = subprocess.run([sys.executable, "-B", "-c", SELFTEST_DRIVER, CONFORM] + [os.path.join(self.top, d) for d in directories],
                              env=environment, capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=HANG_LIMIT)
        return done.returncode, done.stdout, done.stderr

    def test_the_modules_run_at_once(self):
        # Each waits for the other to have started: run one after the other, the first never passes.
        wait = "open(os.path.join(os.path.dirname(__file__), os.path.basename(__file__) + '.started'), 'w').close()\n" \
               "        other = os.path.join(os.path.dirname(__file__), '%s.started')\n" \
               "        deadline = time.time() + %d\n" \
               "        while not os.path.exists(other) and time.time() < deadline: time.sleep(0.01)\n" \
               "        self.assertTrue(os.path.exists(other))"

        def two_that_meet(seconds):
            self.module("a", "test_one.py", PASSING % (wait % ("test_two.py", seconds)))
            self.module("a", "test_two.py", PASSING % (wait % ("test_one.py", seconds)))

        two_that_meet(HANG_LIMIT)
        status, out, err = self.selftest("a", width=2)
        self.assertEqual(status, 0, err)
        self.assertEqual(out, "out of test_one.py\nout of test_two.py\n")
        # The same modules in the serial run wait in vain: the test above can fail.
        for name in os.listdir(os.path.join(self.top, "a")):
            if name.endswith(".started"):
                os.unlink(os.path.join(self.top, "a", name))
        two_that_meet(20)  # limit: the serial run waits it out
        self.assertEqual(self.selftest("a", width=1)[0], 1)

    def test_output_and_status_are_those_of_the_serial_run(self):
        # The first module takes longest; the later ones fail with statuses of their own.
        self.module("a", "test_first.py", PASSING % "time.sleep(1.5)")
        self.module("a", "test_second.py", PASSING % "self.fail('second')")
        self.module("b", "test_third.py", "import os, unittest\nclass T(unittest.TestCase):\n    def test_it(self):\n        os._exit(7)\n")
        self.module("b", "test_fourth.py", PASSING % "pass")
        self.module("c", "test_fifth.py", PASSING % "pass")
        status, out, err = self.selftest("a", "b", "c", width=5)
        serial = self.selftest("a", "b", "c", serial=True)
        # The serial run ends at the first directory that fails, with its status.
        self.assertEqual((status, serial[0]), (1, 1))
        self.assertEqual(out, "out of test_first.py\nout of test_fourth.py\nout of test_fifth.py\n")
        self.assertEqual(serial[1], "out of test_first.py\n")
        # What each printed, whole and in the serial order, whichever ended first.
        self.assertLess(err.index("err of test_first.py"), err.index("AssertionError: second"))
        self.assertLess(err.index("AssertionError: second"), err.index("err of test_fourth.py"))
        self.assertLess(err.index("err of test_fourth.py"), err.index("err of test_fifth.py"))
        # Only a later failure: its status is the one given, as the serial run gives it.
        os.unlink(os.path.join(self.top, "a", "test_second.py"))
        self.assertEqual(self.selftest("a", "b", "c", width=5)[0], 7)
        self.assertEqual(self.selftest("a", "b", "c", serial=True)[0], 7)
        os.unlink(os.path.join(self.top, "b", "test_third.py"))
        self.assertEqual(self.selftest("a", "b", "c", width=5)[0], 0)
        self.assertEqual(self.selftest("a", "b", "c", serial=True)[0], 0)

    def test_each_run_is_capped_and_told_it_is_under_test_and_in_no_session(self):
        probe = ("import os, resource, sys, unittest\nclass T(unittest.TestCase):\n    def test_it(self):\n"
                 "        self.assertEqual(resource.getrlimit(resource.RLIMIT_AS)[0], %d)\n"
                 "        self.assertEqual(os.environ.get('NASHI_CONFORM_SELFTEST'), '1')\n"
                 "        self.assertEqual(os.environ.get('PYTHONDONTWRITEBYTECODE'), '1')\n"
                 "        self.assertNotIn('NASHI_CONFORM_SESSION', os.environ)\n"
                 "        self.assertEqual(os.environ.get('NASHI_CONFORM_SERIAL'), '1')\n") % self.command.SELFTEST_MEMORY
        self.module("a", "test_one.py", probe)
        self.module("a", "test_two.py", probe)
        status, _, err = self.selftest("a", width=2, env={"NASHI_CONFORM_SESSION": "ab" * 8})
        self.assertEqual(status, 0, err)
        self.assertEqual(err.count("Ran 1 test"), 2)
        # The same module fails where the cap is not set: the assertion can fail.
        self.module("a", "test_two.py", probe.replace("%d)" % self.command.SELFTEST_MEMORY, "-1)"))
        self.assertEqual(self.selftest("a", width=2)[0], 1)

    def test_a_module_without_a_test_fails_named(self):
        self.module("a", "test_one.py", PASSING % "pass")
        self.module("a", "test_empty.py", "import unittest\n")
        status, _, err = self.selftest("a", width=2)
        self.assertEqual(status, 5)
        self.assertIn("conform: no test ran in %s" % os.path.relpath(os.path.join(self.top, "a", "test_empty.py"), os.path.dirname(os.path.dirname(HERE))), err)
        # A directory of no test at all is one run of discover, which says so as the serial run does.
        os.makedirs(os.path.join(self.top, "none"))
        self.assertEqual(self.selftest("none", width=2)[0], 5)
        self.assertEqual(self.selftest("none", serial=True)[0], 5)

    def test_the_units_are_what_discover_loads(self):
        self.module("a", "test_b.py", PASSING % "pass")
        self.module("a", "test_a.py", PASSING % "pass")
        self.module("a", "test-c.py", PASSING % "pass")
        self.module("a", "Test_d.py", PASSING % "pass")
        self.module("a", "helper.py", PASSING % "pass")
        os.makedirs(os.path.join(self.top, "a", "test_dir.py"))
        os.makedirs(os.path.join(self.top, "a", "plain"))
        self.module("a", "plain/test_x.py", PASSING % "pass")
        self.module("a", "pkg/__init__.py", "")
        self.module("a", "pkg/test_y.py", PASSING % "pass")
        directory = os.path.join(self.top, "a")
        units = self.command.selftest_units(directory)
        # In the order discover takes them: the sorted names of the directory.
        self.assertEqual([unit[1] for unit in units], [["-s", os.path.join(directory, "pkg"), "-t", directory, "-p", "test_*.py"],
                                                       ["-s", directory, "-p", "test_a.py"], ["-s", directory, "-p", "test_b.py"]])
        # The tests the units run are the tests discover runs on the whole directory.
        def ran(*arguments):
            done = subprocess.run([sys.executable, "-B", "-m", "unittest", "discover", "-v"] + list(arguments), capture_output=True, text=True,
                                  env=dict(os.environ, PYTHONDONTWRITEBYTECODE="1"))
            return sorted(line.split(" ... ")[0] for line in done.stderr.splitlines() if " ... " in line)
        whole = ran("-s", directory, "-p", "test_*.py")
        self.assertEqual(len(whole), 3)
        self.assertEqual(sorted(test for unit in units for test in ran(*unit[1])), whole)

    def test_as_many_at_once_as_the_limits_of_harness_limited_hold(self):
        units = [("u%d" % n, []) for n in range(20)]
        answers = []

        def limited(argv, **options):
            self.assertEqual(argv[1:], ["--limits"])
            self.assertEqual(argv[0], os.path.join(os.path.dirname(os.path.dirname(HERE)), "harness", "limited"))
            return answers.pop(0)

        cap = self.command.SELFTEST_MEMORY
        with unittest.mock.patch.object(self.command.subprocess, "run", limited):
            for cpus, memory, width in ((32, 16 * cap, 16), (4, 16 * cap, 4), (32, 3 * cap, 3), (64, 64 * cap, 20), (1, 1, 1), (8, cap - 1, 1)):
                answers.append(subprocess.CompletedProcess([], 0, json.dumps({"cpus": cpus, "memory_max": memory}).encode(), b""))
                self.assertEqual(self.command.selftest_width(units), width, (cpus, memory))
            for answer in (subprocess.CompletedProcess([], 2, b"", b"no"), subprocess.CompletedProcess([], 0, b"not json", b""),
                           subprocess.CompletedProcess([], 0, b'{"cpus": 0, "memory_max": 5}', b""),
                           subprocess.CompletedProcess([], 0, b'{"cpus": true, "memory_max": 5}', b""),
                           subprocess.CompletedProcess([], 0, b'{"cpus": 2}', b"")):
                answers.append(answer)
                with unittest.mock.patch("sys.stderr") as err:
                    self.assertIsNone(self.command.selftest_width(units))
                self.assertIn("harness/limited --limits gave no limits", "".join(call.args[0] for call in err.write.call_args_list))
        # The real harness/limited answers on this machine.
        self.assertGreaterEqual(self.command.selftest_width(units), 1)

    def test_without_limits_no_test_runs_and_the_tests_fail(self):
        self.module("a", "test_one.py", PASSING % "pass")
        with unittest.mock.patch.object(self.command, "selftest_width", lambda units: None), \
                unittest.mock.patch.object(self.command, "selftest_directories", lambda: (os.path.join(self.top, "a"),)), \
                unittest.mock.patch.dict(os.environ, {}, clear=False):
            os.environ.pop(self.command.SERIAL, None)
            started = []
            with unittest.mock.patch.object(self.command.subprocess, "Popen", lambda *a, **k: started.append(a)):
                self.assertEqual(self.command.selftest(), self.command.runner.FAILED)
            self.assertEqual(started, [])

    def test_a_directory_that_cannot_be_listed_fails_the_tests(self):
        self.module("a", "test_one.py", PASSING % "pass")
        status, out, err = self.selftest("a", "missing", width=2)
        self.assertEqual((status, out), (3, ""))
        self.assertIn("conform: the comparator's own tests cannot be listed: No such file or directory", err)
        self.assertNotIn("Ran ", err)

    def test_the_real_directories_run_at_once_unless_the_switch_is_set(self):
        command = self.command
        self.assertEqual(command.selftest_directories(), (os.path.join(os.path.dirname(HERE), "comparator"), os.path.dirname(command.runner.__file__),
                                                         os.path.dirname(command.verify.__file__)))
        names = [unit[0] for directory in command.selftest_directories() for unit in command.selftest_units(directory)]
        self.assertIn("tools/comparator/test_conform.py", names)
        self.assertIn("conformance/ProbeKit/Linux/test_runner.py", names)
        self.assertIn("conformance/verification/test_verify.py", names)


if __name__ == "__main__":
    unittest.main()
