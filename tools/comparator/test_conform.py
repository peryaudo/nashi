# SPDX-License-Identifier: Apache-2.0
"""Tests of the judge: the five results, the filter, the holdout, STATUS.json, the lists of passing
probes, the ratchet, and the merge gate. Each test builds a small conformance tree in a temporary
directory and judges it, mostly through the tools/conform command line."""
import hashlib
import json
import os
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import judge  # noqa: E402

CONFORM = os.path.join(os.path.dirname(HERE), "conform")
PUBLIC, HOLDOUT = judge.PUBLIC, judge.HOLDOUT
SECRET = "holdout_only_name"


def records(value=1):
    return [{"key": "v", "kind": "value", "value": value}]


class Tree:
    def __init__(self, root):
        self.root = root
        self.results = os.path.join(root, *judge.DEFAULT_RESULTS)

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
        for path in (self.golden_path(probe_id, kind), self.result_path(probe_id, kind)):
            if os.path.exists(path):
                os.remove(path)
        if golden is not None:
            self.write(self.golden_path(probe_id, kind), json.dumps({"probe": probe_id, "records": records(golden)}))
        if actual is not None:
            document = {"probe": probe_id, "status": status, "records": records(actual)}
            document.update(result_fields)
            self.write(self.result_path(probe_id, kind), json.dumps(document))

    def digest(self, probe_id):
        with open(self.source(probe_id), "rb") as f:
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
        document = '{"probe": "M/A/bad", "records": [{"key": "v", "kind": "value", "value": %s}]}'
        cases = (("1e1000000", "3e1000000"), ("1.0", "1e99999999999999999999"), ("1e99999999999999999999", "1.0"), ("1.0", "1e1000000"))
        for golden, actual in cases:
            self.tree.probe("M/A/bad")
            self.tree.probe("M/A/good")
            self.tree.write(self.tree.golden_path("M/A/bad"), document % golden)
            self.tree.write(self.tree.result_path("M/A/bad"), document % actual)
            self.assertEqual(self.result("M/A/bad")[0], "FAIL")
            self.assertEqual(self.result("M/A/good")[0], "PASS")
            code, out = self.tree.conform()
            self.assertEqual(code, 1, out)
            self.assertNotIn("Traceback", out)
            self.assertIn("FAIL", out)
            self.assertIn("M/A/bad", out)
            self.assertEqual(self.tree.listed(), ["M/A/good"])
            self.assertEqual(self.tree.status()["total"]["pass"], 1)
            self.tree.listing(PUBLIC, ["M/A/bad", "M/A/good"])
            code, out = self.tree.conform("--ratchet")
            self.assertEqual(code, 1, out)
            self.assertNotIn("Traceback", out)
            self.assertIn("M/A/bad", out)
            os.remove(self.tree.path(*judge.PASSING_FILES[PUBLIC]))
            os.remove(self.tree.path("conformance", "STATUS.json"))

    def test_no_golden(self):
        self.tree.probe("M/A/p", golden=None)
        self.assertEqual(self.result("M/A/p")[0], "NO_GOLDEN")

    def test_no_golden_even_if_the_probe_traps(self):
        self.tree.probe("M/A/p", golden=None, status="trap", trap="X.y()")
        self.assertEqual(self.result("M/A/p")[0], "NO_GOLDEN")

    def test_trap(self):
        self.tree.probe("M/A/p", status="trap", trap="UIView.layoutSubviews()")
        result, details = self.result("M/A/p")
        self.assertEqual(result, "TRAP")
        self.assertIn("UIView.layoutSubviews()", details[0])

    def test_quarantined_wins_over_everything(self):
        self.tree.probe("M/A/pass")
        self.tree.probe("M/A/fail", actual=2)
        self.tree.probe("M/A/nogolden", golden=None)
        self.tree.probe("M/A/trap", status="trap")
        self.tree.quarantine("M/A/pass", "M/A/fail", "M/A/nogolden", "M/A/trap")
        self.assertEqual(set(self.tree.results_by_id().values()), {"QUARANTINED"})

    def test_quarantine_lists_exact_ids(self):
        self.tree.probe("M/A/p", actual=2)
        self.tree.probe("M/A/p2", actual=2)
        self.tree.write(self.tree.path("conformance", "quarantine.txt"), "# unstable on the simulator\n\nM/A/p2 3 runs disagreed\n")
        self.assertEqual(self.tree.results_by_id(), {"M/A/p": "FAIL", "M/A/p2": "QUARANTINED"})

    def test_a_missing_linux_result_fails(self):
        self.tree.probe("M/A/p", actual=None)
        result, details = self.result("M/A/p")
        self.assertEqual(result, "FAIL")
        self.assertIn("no Linux result", details[0])

    def test_a_run_that_did_not_finish_fails(self):
        for status in ("crash", "timeout", None, "", "OK", "pass", True, 0):
            self.tree.probe("M/A/p", status=status)
            self.assertEqual(self.result("M/A/p")[0], "FAIL", status)

    def test_a_document_without_a_status_is_a_finished_run(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q", actual=2)
        for probe_id, value in (("M/A/p", 1), ("M/A/q", 2)):
            document = {"schema": 1, "probe": probe_id, "records": records(1), "screenshots": []}
            self.tree.write(self.tree.golden_path(probe_id), json.dumps(document))
            self.tree.write(self.tree.result_path(probe_id), json.dumps(dict(document, records=records(value))))
        self.assertEqual(self.tree.results_by_id(), {"M/A/p": "PASS", "M/A/q": "FAIL"})

    def test_an_unreadable_result_fails(self):
        self.tree.probe("M/A/p")
        for text in ("", "{", "[]", "null", '{"probe": "M/A/p", "status": "ok"}', '{"probe": "M/A/p"}', '{"probe": "M/A/p", "status": "ok", "records": {}}'):
            self.tree.write(self.tree.result_path("M/A/p"), text)
            self.assertEqual(self.result("M/A/p")[0], "FAIL", text)

    def test_a_result_of_another_probe_fails(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q")
        os.replace(self.tree.result_path("M/A/q"), self.tree.result_path("M/A/p"))
        self.assertEqual(self.result("M/A/p")[0], "FAIL")
        self.tree.write(self.tree.result_path("M/A/p"), json.dumps({"status": "ok", "records": records()}))
        self.assertEqual(self.result("M/A/p")[0], "FAIL")

    def test_an_unreadable_golden_fails(self):
        self.tree.probe("M/A/p")
        for text in ("", "{", "[]", '{"records": 3}', '{"probe": "M/A/q", "records": []}', '{"status": "trap", "records": []}'):
            self.tree.write(self.tree.golden_path("M/A/p"), text)
            self.assertEqual(self.result("M/A/p")[0], "FAIL", text)

    def test_a_golden_of_an_older_probe_source_is_no_golden(self):
        self.tree.probe("M/A/p")
        digest = self.tree.digest("M/A/p")
        golden = {"probe": "M/A/p", "records": records(), "source_sha256": digest}
        self.tree.write(self.tree.golden_path("M/A/p"), json.dumps(golden))
        self.assertEqual(self.result("M/A/p")[0], "PASS")
        self.tree.write(self.tree.source("M/A/p"), "// edited\n")
        self.assertEqual(self.result("M/A/p")[0], "NO_GOLDEN")

    def test_a_result_of_an_older_probe_source_fails(self):
        self.tree.probe("M/A/p", source_sha256="0" * 64)
        self.assertEqual(self.result("M/A/p")[0], "FAIL")
        digest = self.tree.digest("M/A/p")
        self.tree.probe("M/A/p", source_sha256=digest)
        self.assertEqual(self.result("M/A/p")[0], "PASS")

    def test_the_float_rule_reaches_the_judge(self):
        self.tree.probe("M/A/near", golden=0.5, actual=0.500001)
        self.tree.probe("M/A/far", golden=0.5, actual=0.50001)
        self.assertEqual(self.tree.results_by_id(), {"M/A/near": "PASS", "M/A/far": "FAIL"})

    def test_the_system_font_rule_applies_only_under_systemfont(self):
        text = lambda width: [{"key": "t", "kind": "text", "value": {"lines": [{"range": [0, 2]}], "width": width, "height": 20.0}}]
        for probe_id in ("M/SystemFont/p", "M/Other/p", "M/Other/SystemFont", "SystemFont/A/p"):
            self.tree.probe(probe_id)
            self.tree.write(self.tree.golden_path(probe_id), json.dumps({"probe": probe_id, "records": text(100.0)}))
            self.tree.write(self.tree.result_path(probe_id), json.dumps({"probe": probe_id, "status": "ok", "records": text(104.0)}))
        self.assertEqual(self.tree.results_by_id(), {"M/SystemFont/p": "PASS", "M/Other/p": "FAIL", "M/Other/SystemFont": "FAIL", "SystemFont/A/p": "FAIL"})


class Discovery(Case):
    def test_only_swift_files_are_probes_and_ids_come_from_paths(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/B/q")
        self.tree.write(self.tree.path("conformance", "probes", "M", "A", "notes.md"), "x")
        self.assertEqual(sorted(self.tree.results_by_id()), ["M/A/p", "M/B/q"])

    def test_a_probe_outside_an_area_is_an_error(self):
        for parts in (("M", "p.swift"), ("M", "A", "deeper", "p.swift"), ("M", "A", "bad-name.swift")):
            with tempfile.TemporaryDirectory() as directory:
                tree = Tree(directory)
                tree.probe("M/A/ok")
                tree.write(tree.path("conformance", "probes", *parts), "x")
                code, out = tree.conform()
                self.assertEqual(code, 2, out)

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
        for args in ((), ("--holdout",), ("--ratchet",), ("--gate", "--holdout", "--filter", "M/A")):
            code, out = self.tree.conform(*args)
            self.assertEqual(code, 0, out)

    def test_a_visible_file_under_a_visible_wrong_place_is_still_an_error(self):
        self.tree.probe("M/A/p")
        self.tree.write(self.tree.path("conformance", "probes", "M", "A", "deeper", ".x", "p.swift"), "x")
        self.assertEqual(self.tree.conform()[0], 0)
        self.tree.write(self.tree.path("conformance", "probes", "M", "A", "deeper", "p.swift"), "x")
        self.assertEqual(self.tree.conform()[0], 2)

    def test_an_id_in_both_sets_is_an_error(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/p", HOLDOUT)
        self.assertEqual(self.tree.conform("--holdout")[0], 2)
        self.assertEqual(self.tree.conform("--ratchet")[0], 2)

    def test_a_malformed_list_is_an_error(self):
        self.tree.probe("M/A/p")
        self.tree.write(self.tree.path("conformance", "PASSING.txt"), "not-an-id\n")
        self.assertEqual(self.tree.conform()[0], 2)
        self.assertEqual(self.tree.conform("--ratchet")[0], 2)

    def test_an_empty_tree(self):
        self.assertEqual(self.tree.conform()[0], 0)
        self.assertEqual(self.tree.files(), {})
        self.assertEqual(self.tree.conform("--ratchet")[0], 0)
        self.assertEqual(self.tree.conform("--filter", "M/A")[0], 1)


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
            code, out = self.tree.conform("--filter", prefix)
            self.assertEqual(code, 1, prefix)
            self.assertIn("no probes match", out)

    def test_an_unusable_filter_is_an_error(self):
        for prefix in ("../x", "..", "/abs", "a//b", "a b", "*", "", "a/b/c/d", "a.b"):
            self.assertEqual(self.tree.conform("--filter", prefix)[0], 2, prefix)

    def test_failures_outside_the_filter_do_not_count(self):
        self.tree.probe("Foundation/Data/a", actual=2)
        self.assertEqual(self.tree.conform("--filter", "Foundation/IndexSet")[0], 0)
        self.assertEqual(self.tree.conform("--filter", "Foundation")[0], 1)
        self.assertEqual(self.tree.conform()[0], 1)


class ExitCodeAndOutput(Case):
    def test_exit_code_follows_the_results(self):
        self.tree.probe("M/A/p")
        self.assertEqual(self.tree.conform()[0], 0)
        for change in (dict(actual=2), dict(golden=None), dict(status="trap"), dict(actual=None)):
            with tempfile.TemporaryDirectory() as directory:
                tree = Tree(directory)
                tree.probe("M/A/p")
                tree.probe("M/A/q", **change)
                self.assertEqual(tree.conform()[0], 1, change)

    def test_quarantined_probes_do_not_fail_a_run(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q", actual=2)
        self.tree.quarantine("M/A/q")
        code, out = self.tree.conform()
        self.assertEqual(code, 0, out)
        self.assertIn("1 QUARANTINED", out)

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
        self.assertEqual(data["areas"]["M/A"]["public"], {"total": 2, "pass": 1, "fail": 1, "no_golden": 0, "quarantined": 0, "trap": 0})

    def test_modes_exclude_each_other(self):
        self.assertEqual(self.tree.conform("--ratchet", "--gate")[0], 2)
        self.assertEqual(self.tree.conform("--no-such-option")[0], 2)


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
                     ["--gate", "--holdout", "--filter", "M/A"], ["--gate", "--holdout", "--filter", "M/A", "--json"]):
            code, out = self.tree.conform(*args)
            self.assertEqual(code, 1, args)
            self.assertNotIn(SECRET, out, args)
            self.assertNotIn("secret-", out, args)
            self.assertIn("M/A", out, args)

    def test_holdout_goldens_and_results_are_kept_apart(self):
        self.assertIn(os.path.join("goldens", "_holdout"), self.tree.golden_path("M/A/x", HOLDOUT))
        self.tree.probe("M/A/h2", HOLDOUT)
        os.makedirs(os.path.dirname(self.tree.golden_path("M/A/h2")), exist_ok=True)
        os.replace(self.tree.golden_path("M/A/h2", HOLDOUT), self.tree.golden_path("M/A/h2"))
        report = judge.run(self.tree.root, holdout=True, write=False)
        self.assertEqual([e["result"] for e in report.entries if e["id"] == "M/A/h2"], ["NO_GOLDEN"])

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

    def test_status_counts(self):
        self.tree.probe("M/A/pass")
        self.tree.probe("M/A/pass2")
        self.tree.probe("M/A/fail", actual=2)
        self.tree.probe("M/B/nogolden", golden=None)
        self.tree.probe("M/B/trap", status="trap")
        self.tree.probe("N/C/quarantined")
        self.tree.probe("M/A/h1", HOLDOUT)
        self.tree.probe("M/A/h2", HOLDOUT, actual=2)
        self.tree.quarantine("N/C/quarantined")
        self.tree.conform("--holdout")
        status = self.tree.status()
        zero = {"total": 0, "pass": 0, "fail": 0, "no_golden": 0, "quarantined": 0, "trap": 0}
        self.assertEqual(status["modules"]["M"]["areas"]["A"], {"public": dict(zero, total=3, **{"pass": 2}, fail=1), "holdout": dict(zero, total=2, **{"pass": 1}, fail=1)})
        self.assertEqual(status["modules"]["M"]["areas"]["B"], {"public": dict(zero, total=2, no_golden=1, trap=1)})
        self.assertEqual({k: v for k, v in status["modules"]["M"].items() if k != "areas"}, dict(zero, total=7, **{"pass": 3}, fail=2, no_golden=1, trap=1))
        self.assertEqual({k: v for k, v in status["modules"]["N"].items() if k != "areas"}, dict(zero, total=1, quarantined=1))
        self.assertEqual(status["total"], dict(zero, total=8, **{"pass": 3}, fail=2, no_golden=1, trap=1, quarantined=1))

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
        self.assertEqual(after["modules"]["M"]["pass"], 3)
        self.tree.conform("--filter", "M/A/p")
        self.assertEqual(self.tree.status(), after)

    def test_an_area_without_probes_leaves_the_status(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/B/p")
        self.tree.conform()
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

    def test_no_write_ratchet_and_gate_change_nothing(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/h", HOLDOUT)
        before = self.tree.files()
        for args in (["--no-write"], ["--no-write", "--holdout"], ["--ratchet"], ["--gate", "--holdout", "--filter", "M/A"]):
            self.assertEqual(self.tree.conform(*args)[0], 0, args)
            self.assertEqual(self.tree.files(), before, args)
        self.tree.conform("--holdout")
        self.assertNotEqual(self.tree.files(), before)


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

    def test_every_way_of_not_passing_violates_it(self):
        for change in (dict(actual=2), dict(golden=None), dict(status="trap"), dict(actual=None), dict(status="crash")):
            self.tree.probe("M/A/q", **change)
            code, out = self.tree.conform("--ratchet")
            self.assertEqual(code, 1, change)
            self.assertIn("RATCHET M/A/q", out)
            self.assertNotIn("RATCHET M/A/p", out)

    def test_deleting_a_listed_probe_violates_it(self):
        os.remove(self.tree.source("M/A/q"))
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 1)
        self.assertIn("RATCHET M/A/q", out)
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

    def test_a_plain_run_reports_violations_in_its_scope(self):
        self.tree.probe("M/B/p")
        self.tree.probe("M/A/q", actual=2)
        code, data = self.tree.json()
        self.assertEqual([v["id"] for v in data["ratchet"]["probes"]], ["M/A/q"])
        code, data = self.tree.json("--filter", "M/B")
        self.assertEqual((code, data["ratchet"]["probes"]), (0, []))

    def test_the_ratchet_takes_no_filter(self):
        self.assertEqual(self.tree.conform("--ratchet", "--filter", "M/A")[0], 2)


class Gate(Case):
    ARGS = ("--gate", "--holdout", "--filter", "M/A")

    def setUp(self):
        super().setUp()
        for index in range(3):
            self.tree.probe("M/A/p%d" % index)
        self.tree.probe("M/A/h0", HOLDOUT)

    def closed(self, expect):
        code, out = self.tree.conform(*self.ARGS)
        self.assertEqual(code, 1, out)
        self.assertIn(expect, out)
        self.assertIn("gate closed", out)

    def test_open(self):
        code, out = self.tree.conform(*self.ARGS)
        self.assertEqual(code, 0, out)
        self.assertIn("gate open", out)

    def test_needs_the_holdout_and_a_filter(self):
        self.assertEqual(self.tree.conform("--gate", "--filter", "M/A")[0], 2)
        self.assertEqual(self.tree.conform("--gate", "--holdout")[0], 2)
        self.assertEqual(self.tree.conform("--gate")[0], 2)

    def test_closed_for_an_area_without_probes(self):
        self.assertEqual(self.tree.conform("--gate", "--holdout", "--filter", "M/Z")[0], 1)

    def test_closed_without_a_holdout_probe(self):
        os.remove(self.tree.source("M/A/h0", HOLDOUT))
        self.closed("no holdout probe")

    def test_closed_without_a_public_probe(self):
        for index in range(3):
            os.remove(self.tree.source("M/A/p%d" % index))
        self.closed("no public probe")

    def test_closed_when_one_side_is_entirely_quarantined(self):
        self.tree.quarantine("M/A/h0")
        self.closed("no holdout probe")
        self.tree.quarantine("M/A/p0", "M/A/p1", "M/A/p2")
        self.closed("no public probe")

    def test_open_with_some_probes_quarantined(self):
        self.tree.probe("M/A/p1", actual=2)
        self.tree.probe("M/A/h1", HOLDOUT, actual=2)
        self.tree.quarantine("M/A/p1", "M/A/h1")
        self.assertEqual(self.tree.conform(*self.ARGS)[0], 0)

    def test_closed_by_every_result_but_pass(self):
        for kind, name in ((PUBLIC, "M/A/p1"), (HOLDOUT, "M/A/h0")):
            for change in (dict(actual=2), dict(golden=None), dict(status="trap"), dict(actual=None)):
                with tempfile.TemporaryDirectory() as directory:
                    tree = Tree(directory)
                    for index in range(3):
                        tree.probe("M/A/p%d" % index)
                    tree.probe("M/A/h0", HOLDOUT)
                    tree.probe(name, kind, **change)
                    code, out = tree.conform(*self.ARGS)
                    self.assertEqual(code, 1, (kind, change))
                    self.assertIn("do not pass", out)

    def test_every_area_under_the_filter_must_qualify(self):
        self.tree.probe("M/B/p")
        self.assertEqual(self.tree.conform(*self.ARGS)[0], 0)
        code, out = self.tree.conform("--gate", "--holdout", "--filter", "M")
        self.assertEqual(code, 1)
        self.assertIn("M/B: no holdout probe", out)

    def test_failures_in_other_areas_do_not_close_it(self):
        self.tree.probe("M/B/p", actual=2)
        self.tree.probe("M/B/h", HOLDOUT, actual=2)
        self.assertEqual(self.tree.conform(*self.ARGS)[0], 0)

    def test_closed_by_a_ratchet_violation_anywhere(self):
        self.tree.probe("N/Z/p", actual=2)
        self.tree.listing(PUBLIC, ["N/Z/p"])
        self.closed("the ratchet is violated in: N/Z")
        self.tree.listing(PUBLIC, [])
        self.tree.probe("N/Y/h", HOLDOUT, actual=2)
        self.tree.listing(HOLDOUT, ["N/Y/h"])
        self.closed("the ratchet is violated in: N/Y")

    def test_divergent_rates_close_it(self):
        report = judge.run(self.tree.root, prefix="M/A", holdout=True, mode="gate")
        self.assertEqual(report.gate, [])
        self.tree.probe("M/A/h0", HOLDOUT, actual=2)
        report = judge.run(self.tree.root, prefix="M/A", holdout=True, mode="gate")
        self.assertTrue(any("differ by more than 10 points" in reason for reason in report.gate), report.gate)


class StatusReaders(Case):
    def test_the_readme_status_tool_can_read_the_status(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/q", actual=2)
        self.tree.conform()
        modules = self.tree.status()["modules"]
        self.assertEqual((modules["M"]["total"], modules["M"]["pass"]), (2, 1))


if __name__ == "__main__":
    unittest.main()
