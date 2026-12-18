# SPDX-License-Identifier: Apache-2.0
"""Tests of the verification of the judges (verify.py), on trees made here.

A verification that held whatever the judges did would prove nothing, so most of these tests
give it a judge that is blind to one kind of break, in the comparator's decision or in the
command, and require that it says so. Run by `tools/conform --selftest`, and so by `make check`.
"""
import contextlib
import hashlib
import io
import json
import os
import shutil
import sys
import tempfile
import unittest
from decimal import Decimal

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import verify  # noqa: E402
from verify import compare, judge, runner  # noqa: E402

PUBLIC, HOLDOUT = judge.PUBLIC, judge.HOLDOUT
CONFORM = os.path.join(verify.REPO, "tools", "conform")
SECRET = "withheld_name"
# A probe every kind of break applies to: (key, JSON text of the value).
RICH = (("count", "3"), ("flag", "true"), ("name", '"abc"'), ("ratio", "1.5"), ("items", "[1, 2, 3]"))
INTEGERS = (("count", "3"),)
BROKEN_PROBE_NAMES = sorted(entry[0] for entry in verify.BROKEN_PROBES)
NAMES = [entry[0] for entry in verify.BROKEN_IMPLEMENTATIONS + (verify.UNIMPLEMENTED,)]


# ---- judges that are blind to one kind of break ----

def everywhere(value, change):
    if type(value) is list:
        return change([everywhere(item, change) for item in value])
    if type(value) is dict:
        return change({key: everywhere(item, change) for key, item in value.items()})
    return change(value)


def blind_to_values(change, whole=None):
    """A comparator that does not see what `change` levels out in the recorded values."""
    real = compare.compare_documents

    def levelled(document):
        if type(document) is not dict or type(document.get("records")) is not list:
            return document
        return dict(document, records=[dict(r, value=everywhere(r["value"], change)) if type(r) is dict and "value" in r else r
                                       for r in document["records"]])

    def blind(golden, actual, **options):
        golden, actual = levelled(golden), levelled(actual)
        if whole:
            golden, actual = whole(golden, actual)
        return real(golden, actual, **options)

    compare.compare_documents = blind
    return lambda: setattr(compare, "compare_documents", real)


def blind_to_status(status):
    """A judge that takes a run that ended with `status` for one that passed."""
    real = judge.examine

    def blind(root, kind, probe_id, quarantine, results_dir):
        document, _ = judge.load_document(results_dir, (), judge.RESULT_DIRS[kind] + verify.document_parts(probe_id), "Linux result", secret=True)
        if type(document) is dict and document.get("status") == status:
            return judge.PASS, [], True
        return real(root, kind, probe_id, quarantine, results_dir)

    judge.examine = blind
    return lambda: setattr(judge, "examine", real)


def common_records(golden, actual):
    if type(actual) is dict and type(actual.get("records")) is list:
        size = min(len(golden["records"]), len(actual["records"]))
        return dict(golden, records=golden["records"][:size]), dict(actual, records=actual["records"][:size])
    return golden, actual


def blind_ratchet(alter):
    real = judge.run

    def blind(root, **options):
        report = real(root, **options)
        if options.get("mode") == "ratchet":
            alter(report)
        return report

    judge.run = blind
    return lambda: setattr(judge, "run", real)


def nothing_violates(report):
    del report.ratchet[:]


def everything_violates(report):
    report.ratchet.append({"id": "Mod/Area/other", "set": PUBLIC, "result": "FAIL", "details": []})


def blind_to_result(result):
    """A ratchet that does not report a listed probe that is now `result`."""
    def alter(report):
        report.ratchet[:] = [violation for violation in report.ratchet if violation["result"] != result]
    return alter


def blind_recording():
    real = judge.record
    judge.record = lambda *arguments: None
    return lambda: setattr(judge, "record", real)


BLIND = {
    "integer_off_by_one": lambda: blind_to_values(lambda v: 0 if type(v) is int else v),
    "boolean_inverted": lambda: blind_to_values(lambda v: False if type(v) is bool else v),
    "string_changed": lambda: blind_to_values(lambda v: "" if type(v) is str else v),
    "float_imprecise": lambda: blind_to_values(lambda v: Decimal("0.0") if type(v) is Decimal else v),
    "value_missing": lambda: blind_to_values(lambda v: None),
    "element_dropped": lambda: blind_to_values(lambda v: [] if type(v) is list else v),
    "elements_reordered": lambda: blind_to_values(lambda v: sorted(v, key=verify.dumps) if type(v) is list else v),
    "record_missing": lambda: blind_to_values(lambda v: v, whole=common_records),
    "crash": lambda: blind_to_status("crash"),
    "hang": lambda: blind_to_status("timeout"),
    "unimplemented": lambda: blind_to_status("trap"),
    "ratchet_never_violated": lambda: blind_ratchet(nothing_violates),
    "ratchet_always_violated": lambda: blind_ratchet(everything_violates),
    "ratchet_blind_to_fail": lambda: blind_ratchet(blind_to_result("FAIL")),
    "ratchet_blind_to_trap": lambda: blind_ratchet(blind_to_result("TRAP")),
    "lists_not_written": blind_recording,
}

STAND_IN = """import importlib.machinery, importlib.util, sys
sys.dont_write_bytecode = True
sys.path.insert(0, %r)
import test_verify
test_verify.BLIND[%r]()
loader = importlib.machinery.SourceFileLoader("conform_blind", %r)
command = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_blind", loader))
loader.exec_module(command)
sys.exit(command.main())
"""


def blind_command(name):
    """The command tools/conform with a judge blind to `name`."""
    return [sys.executable, "-B", "-c", STAND_IN % (HERE, name, CONFORM)]


# ---- trees ----

class Tree:
    def __init__(self, case):
        self.root = tempfile.mkdtemp()
        case.addCleanup(shutil.rmtree, self.root)
        self.results = self.path("results")
        for parts in (judge.PROBE_DIRS[PUBLIC], judge.PROBE_DIRS[HOLDOUT], ("results",)):
            os.makedirs(self.path(*parts))

    def path(self, *parts):
        return os.path.join(self.root, *parts)

    def write(self, path, text):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)

    def document(self, probe_id, kind, records, **fields):
        with open(self.path(*verify.source_parts(kind, probe_id)), "rb") as f:
            digest = hashlib.sha256(f.read()).hexdigest()
        body = ", ".join('{"key": %s, "kind": "value", "value": %s}' % (json.dumps(key), value) for key, value in records)
        extra = "".join(", %s: %s" % (json.dumps(key), json.dumps(value)) for key, value in fields.items())
        return '{"probe": "%s", "schema": 1, "source_sha256": "%s", "records": [%s], "screenshots": []%s}\n' % (probe_id, digest, body, extra)

    def golden_path(self, probe_id, kind=PUBLIC):
        return self.path(*(judge.GOLDEN_DIRS[kind] + verify.document_parts(probe_id)))

    def result_path(self, probe_id, kind=PUBLIC):
        return os.path.join(self.results, *(judge.RESULT_DIRS[kind] + verify.document_parts(probe_id)))

    def probe(self, probe_id, records=RICH, kind=PUBLIC, actual=None, golden=True):
        self.write(self.path(*verify.source_parts(kind, probe_id)), "// probe %s\n" % probe_id)
        if golden:
            self.write(self.golden_path(probe_id, kind), self.document(probe_id, kind, records))
        self.write(self.result_path(probe_id, kind), self.document(probe_id, kind, records if actual is None else actual))

    def healthy(self):
        self.probe("Mod/Area/rich")
        self.probe("Mod/Area/plain", INTEGERS)
        self.probe("Mod/Area/differs", INTEGERS, actual=(("count", "4"),))
        self.probe("Mod/Area/" + SECRET, kind=HOLDOUT)
        self.probe("Mod/Other/" + SECRET, INTEGERS, kind=HOLDOUT)
        return self

    def files(self):
        found = {}
        for directory, _, names in os.walk(self.root):
            for name in names:
                path = os.path.join(directory, name)
                with open(path, "rb") as f:
                    found[os.path.relpath(path, self.root)] = f.read()
        return found

    def verify(self, strict=True, command=None):
        return verify.run(self.root, self.results, strict, command=command)


class Case(unittest.TestCase):
    def setUp(self):
        self.tree = Tree(self)

    def blinded(self, name):
        self.addCleanup(BLIND[name]())

    def checks(self, verification):
        return {check["name"]: check for _, check in verification.checks()}

    def failing(self, verification):
        return sorted(name for name, check in self.checks(verification).items() if not check["holds"])

    def said(self, verification):
        return "\n".join(verification.lines()) + json.dumps(verification.as_json())


# ---- the kinds ----

class Kinds(Case):
    def test_there_are_ten_kinds_of_broken_implementation_and_each_must_be_fail(self):
        self.assertEqual(len(verify.BROKEN_IMPLEMENTATIONS), 10)
        self.assertEqual(len(set(NAMES)), 11)
        self.assertEqual({entry[3] for entry in verify.BROKEN_IMPLEMENTATIONS}, {"FAIL"})
        self.assertEqual(verify.UNIMPLEMENTED[3], "TRAP")
        self.assertEqual(sorted(BLIND)[:0] + sorted(set(NAMES) - set(BLIND)), [])

    def test_every_kind_changes_a_rich_document_and_differently(self):
        self.tree.probe("Mod/Area/rich")
        with open(self.tree.result_path("Mod/Area/rich")) as f:
            text = f.read()
        changed = set()
        for entry in verify.BROKEN_IMPLEMENTATIONS + (verify.UNIMPLEMENTED,):
            data = entry[4](compare.loads(text), runner.Probe("Mod/Area/rich", False, "", b"// probe Mod/Area/rich\n"))
            self.assertIsNotNone(data, entry[0])
            document = compare.loads(data.decode())
            self.assertEqual((document["probe"], document["schema"]), ("Mod/Area/rich", 1), entry[0])
            self.assertEqual(document["source_sha256"], hashlib.sha256(b"// probe Mod/Area/rich\n").hexdigest(), entry[0])
            changed.add(data)
        self.assertEqual(len(changed), 11)
        self.assertNotIn(text.encode(), changed)

    def test_a_kind_does_not_apply_where_there_is_nothing_of_it(self):
        probe = runner.Probe("Mod/Area/p", False, "", b"")
        by_name = {entry[0]: entry[4] for entry in verify.BROKEN_IMPLEMENTATIONS}
        document = lambda value, kind="value": {"probe": "Mod/Area/p", "schema": 1, "records": [{"key": "v", "kind": kind, "value": value}]}
        for name, value in (("integer_off_by_one", [True, "1", Decimal("1.0"), None]), ("boolean_inverted", [1, 0, "true"]),
                            ("string_changed", [1, {"key": 2}]), ("float_imprecise", [1, "nan", True]), ("value_missing", None),
                            ("element_dropped", {"a": []}), ("elements_reordered", [1, 1]), ("elements_reordered", []), ("elements_reordered", [7]),
                            ("elements_reordered", [Decimal("1.0"), Decimal("1.0000001")]), ("elements_reordered", [{"a": 1, "b": 2}, {"b": 2, "a": 1}]),
                            ("elements_reordered", [[Decimal("1.5")], [Decimal("2.5")]])):
            self.assertIsNone(by_name[name](document(value), probe), (name, value))
        self.assertIsNone(by_name["record_missing"]({"records": []}, probe))
        # Only the exact rule is certain to see a small change: a rectangle may move by a pixel.
        for name in ("integer_off_by_one", "float_imprecise", "elements_reordered"):
            self.assertIsNone(by_name[name](document([1, Decimal("2.5")], kind="geometry"), probe), name)
            self.assertIsNotNone(by_name[name](document([1, Decimal("2.5")]), probe), name)

    def test_what_a_break_changes(self):
        probe = runner.Probe("Mod/Area/p", False, "", b"")
        by_name = {entry[0]: entry[4] for entry in verify.BROKEN_IMPLEMENTATIONS}
        document = {"probe": "Mod/Area/p", "schema": 1, "records": [
            {"key": "a", "kind": "value", "value": None},
            {"key": "b", "kind": "value", "value": {"t": [True, 2, 2], "u": [Decimal("0.0"), "s", 5]}}]}
        values = lambda name: [record["value"] for record in compare.loads(by_name[name](document, probe).decode())["records"]]
        self.assertEqual(values("integer_off_by_one"), [None, {"t": [True, 3, 2], "u": [Decimal("0.0"), "s", 5]}])
        self.assertEqual(values("boolean_inverted"), [None, {"t": [False, 2, 2], "u": [Decimal("0.0"), "s", 5]}])
        self.assertEqual(values("string_changed"), [None, {"t": [True, 2, 2], "u": [Decimal("0.0"), "sx", 5]}])
        self.assertEqual(values("float_imprecise"), [None, {"t": [True, 2, 2], "u": [Decimal("0.00001"), "s", 5]}])
        self.assertEqual(values("value_missing"), [None, None])
        self.assertEqual(values("element_dropped"), [None, {"t": [True, 2], "u": [Decimal("0.0"), "s", 5]}])
        self.assertEqual(values("elements_reordered"), [None, {"t": [2, 2, True], "u": [Decimal("0.0"), "s", 5]}])
        self.assertEqual(values("record_missing"), [None])
        self.assertIs(type(values("integer_off_by_one")[1]["t"][1]), int)
        self.assertIs(type(values("float_imprecise")[1]["u"][0]), Decimal)

    def test_an_imprecise_number_is_beyond_the_tolerance_whatever_its_size(self):
        for text in ("0.0", "-0.0", "1.0", "-5.5", "0.000001", "1e-9", "123456789.25", "1.7e308", "-1.7e308", "5e-324"):
            value = compare.loads(text)
            changed = verify.imprecise(value)
            self.assertFalse(compare.numbers_match(value, changed, compare.GENERIC), text)
            self.assertEqual(compare.loads(verify.dumps(changed)), changed, text)
            self.assertLessEqual(len(verify.dumps(changed)), compare.MAX_NUMBER_LENGTH, text)
        for other in (1, True, "1.0", None, Decimal("NaN"), Decimal("Infinity")):
            self.assertIs(verify.imprecise(other), verify.SAME)

    def test_text_keeps_integers_and_floating_point_numbers_apart(self):
        for text in ("1", "-7", "1.0", "-0.0", "0.000001", "1e-7", "1E+300", "2.5e-300", "12345678901234567890", "true", "null",
                     '"a\\n\\u00e9"', '[1, 1.0, [true, null]]', '{"b": 1, "a": {"c": [1.5]}}'):
            value = compare.loads(text)
            again = compare.loads(verify.dumps(value))
            self.assertEqual(again, value, text)
            self.assertEqual(verify.dumps(again), verify.dumps(value), text)
        self.assertEqual(verify.dumps(compare.loads("[2, 2.0, 2e0]")), "[2,2.0,2.0]")
        self.assertEqual(list(compare.loads(verify.dumps(compare.loads('{"b": 1, "a": 2}')))), ["b", "a"])
        with self.assertRaises(TypeError):
            verify.dumps(1.5)


# ---- (b) ----

class BrokenImplementations(Case):
    def test_every_kind_is_detected_on_a_healthy_tree(self):
        verification = self.tree.healthy().verify()
        self.assertEqual(self.failing(verification), [])
        self.assertTrue(verification.ok())
        checks = self.checks(verification)
        self.assertEqual(sorted(checks), sorted(NAMES + ["mac_runs"] + [entry[0] for entry in verify.BROKEN_PROBES]))
        self.assertEqual(checks["integer_off_by_one"]["summary"], "2 public and 2 holdout passing probes broken")
        self.assertEqual(checks["boolean_inverted"]["summary"], "1 public and 1 holdout passing probes broken")
        self.assertEqual(checks["crash"]["summary"], "2 public and 2 holdout passing probes broken")

    def test_a_judge_blind_to_a_kind_fails_that_kind(self):
        """In the comparator's own decision and in the command, each alone."""
        self.tree.healthy()
        entries = {entry[0]: entry for entry in verify.BROKEN_IMPLEMENTATIONS + (verify.UNIMPLEMENTED,)}
        for name in NAMES:
            tree = verify.Tree(self.tree.root, self.tree.results)
            self.assertEqual(verify.broken_implementation(tree, verify.COMMAND, entries[name])["problems"], [], name)
            check = verify.broken_implementation(tree, blind_command(name), entries[name])
            self.assertFalse(check["holds"], name)
            self.assertTrue(all(problem.startswith("UNDETECTED: ") and "tools/conform" in problem for problem in check["problems"]), (name, check))
            unreported = [problem for problem in check["problems"] if problem.startswith("UNDETECTED: tools/conform does not report the public probes as broken: ")]
            self.assertEqual(len(unreported), 1, (name, check))
            self.assertIn("Mod/Area/rich", unreported[0].split(": ")[2].split(", "), name)
            restore = BLIND[name]()
            try:
                # The verdicts of the unbroken results were taken with the judge that sees.
                check = verify.broken_implementation(tree, verify.COMMAND, entries[name])
            finally:
                restore()
            self.assertFalse(check["holds"], name)
            self.assertIn("UNDETECTED: 1 public and 1 holdout broken probes are not %s: Mod/Area/rich, 1 holdout probes of Mod/Area" % entries[name][3],
                          [problem.replace("2 public and 2", "1 public and 1").replace("Mod/Area/plain, ", "").replace(", 1 holdout probes of Mod/Other", "")
                           for problem in check["problems"]], (name, check))
            self.assertNotIn(SECRET, json.dumps(check), name)

    def test_a_command_that_exits_with_success_on_broken_results_has_not_detected_them(self):
        """In a tree where every probe passes, the exit status alone tells."""
        self.tree.probe("Mod/Area/rich")
        self.tree.probe("Mod/Area/" + SECRET, kind=HOLDOUT)
        tree = verify.Tree(self.tree.root, self.tree.results)
        for entry in verify.BROKEN_IMPLEMENTATIONS + (verify.UNIMPLEMENTED,):
            self.assertEqual(verify.broken_implementation(tree, verify.COMMAND, entry)["problems"], [], entry[0])
            problems = verify.broken_implementation(tree, blind_command(entry[0]), entry)["problems"]
            self.assertEqual(problems[0], "UNDETECTED: tools/conform exits with status 0 on the broken results", entry[0])

    def test_a_blind_judge_fails_the_whole_verification(self):
        self.tree.healthy()
        self.assertEqual(self.failing(self.tree.verify(command=blind_command("boolean_inverted"))), ["boolean_inverted"])
        self.blinded("float_imprecise")
        verification = self.tree.verify(strict=False)
        self.assertEqual(self.failing(verification), ["float_imprecise"])
        self.assertFalse(verification.ok())
        self.assertIn("conform: the verification of the judges fails", verification.lines())

    def test_a_kind_without_a_passing_public_probe_is_not_proven(self):
        self.tree.probe("Mod/Area/plain", INTEGERS)
        self.tree.probe("Mod/Area/" + SECRET, kind=HOLDOUT)
        verification = self.tree.verify()
        unproven = ["boolean_inverted", "element_dropped", "elements_reordered", "float_imprecise", "string_changed"]
        self.assertEqual(self.failing(verification), unproven)
        for name in unproven:
            self.assertEqual(self.checks(verification)[name]["problems"], ["not proven: no public probe that passes records what this break changes"])
        self.assertFalse(verification.ok())

    def test_a_tree_in_which_nothing_passes_proves_nothing(self):
        self.tree.probe("Mod/Area/differs", INTEGERS, actual=(("count", "4"),))
        self.tree.probe("Mod/Area/" + SECRET, kind=HOLDOUT)
        os.remove(self.tree.result_path("Mod/Area/" + SECRET, HOLDOUT))
        verification = self.tree.verify()
        self.assertEqual(self.failing(verification), sorted(NAMES + [entry[0] for entry in verify.BROKEN_PROBES]))
        self.assertIn("not proven: no public probe passes, so there is nothing to break", self.checks(verification)["crash"]["problems"])
        empty = Tree(self)
        self.assertEqual(self.failing(empty.verify()), sorted(NAMES + ["mac_runs"] + [entry[0] for entry in verify.BROKEN_PROBES]))

    def test_a_probe_that_fails_for_another_reason_than_the_break_proves_nothing(self):
        self.tree.healthy()
        tree = verify.Tree(self.tree.root, self.tree.results)
        tree.clean()
        real = judge.examine

        def unusable(root, kind, probe_id, quarantine, results_dir):
            result, details, observed = real(root, kind, probe_id, quarantine, results_dir)
            return result, details, observed and result != judge.FAIL

        judge.examine = unusable
        self.addCleanup(setattr, judge, "examine", real)
        check = verify.broken_implementation(tree, verify.COMMAND, verify.BROKEN_IMPLEMENTATIONS[0])
        self.assertEqual(check["problems"], ["2 public and 2 holdout broken probes are FAIL for another reason than the break: "
                                             "Mod/Area/plain, Mod/Area/rich, 1 holdout probes of Mod/Area, 1 holdout probes of Mod/Other"])

    def test_a_judge_that_fails_everything_proves_nothing(self):
        self.tree.healthy()
        tree = verify.Tree(self.tree.root, self.tree.results)
        tree.clean()
        real = judge.examine
        judge.examine = lambda *arguments: (judge.FAIL, ["no"], True)
        self.addCleanup(setattr, judge, "examine", real)
        boolean = [entry for entry in verify.BROKEN_IMPLEMENTATIONS if entry[0] == "boolean_inverted"][0]
        check = verify.broken_implementation(tree, verify.COMMAND, boolean)
        self.assertEqual(check["problems"], ["1 public and 1 holdout probes that were not broken changed their verdict: "
                                             "Mod/Area/plain, 1 holdout probes of Mod/Other"])

    def test_the_command_must_report_exactly_the_broken_probes(self):
        """A command that fails, but names another probe or other counts, has not detected the break."""
        self.tree.healthy()
        tree = verify.Tree(self.tree.root, self.tree.results)
        boolean = [entry for entry in verify.BROKEN_IMPLEMENTATIONS if entry[0] == "boolean_inverted"][0]
        report = lambda probes, held: json.dumps({"probes": probes, "areas": {
            "Mod/Area": {"public": dict(judge.empty_counts(), total=3, **{"pass": 1}, fail=2), "holdout": held},
            "Mod/Other": {"public": judge.empty_counts(), "holdout": dict(judge.empty_counts(), total=1, **{"pass": 1})}}})
        said = lambda text: [sys.executable, "-c", "import sys; print(%r); sys.exit(1)" % text]
        right = [{"id": "Mod/Area/differs", "result": "FAIL"}, {"id": "Mod/Area/plain", "result": "PASS"}, {"id": "Mod/Area/rich", "result": "FAIL"}]
        one_failed = dict(judge.empty_counts(), total=1, fail=1)
        self.assertEqual(verify.broken_implementation(tree, said(report(right, one_failed)), boolean)["problems"], [])
        wrong = [dict(right[0]), dict(right[1], result="FAIL"), dict(right[2], result="PASS")]
        self.assertEqual(verify.broken_implementation(tree, said(report(wrong, one_failed)), boolean)["problems"],
                         ["UNDETECTED: tools/conform does not report the public probes as broken: Mod/Area/plain, Mod/Area/rich"])
        self.assertEqual(verify.broken_implementation(tree, said(report(right[:2], one_failed)), boolean)["problems"],
                         ["UNDETECTED: tools/conform does not report the public probes as broken: Mod/Area/rich"])
        self.assertEqual(verify.broken_implementation(tree, said(report(right, dict(judge.empty_counts(), total=1, **{"pass": 1}))), boolean)["problems"],
                         ["UNDETECTED: the counts tools/conform reports are not those of the broken probes in: Mod/Area"])


# ---- (c) ----

class BrokenProbes(Case):
    def test_a_broken_probe_is_a_ratchet_violation_and_nothing_else_is(self):
        checks = self.checks(self.tree.healthy().verify())
        self.assertEqual({name: checks[name]["holds"] for name, _, _, _ in verify.BROKEN_PROBES},
                         {"probe_rewritten": True, "probe_removed": True, "holdout_probe_rewritten": True, "probe_fails": True,
                          "probe_traps": True, "holdout_probe_fails": True, "holdout_probe_traps": True})
        self.assertEqual(checks["probe_fails"]["summary"], "Mod/Area/plain, made to fail")
        self.assertEqual(checks["probe_traps"]["summary"], "Mod/Area/plain, made to trap")
        self.assertEqual(checks["holdout_probe_fails"]["summary"], "a holdout probe of Mod/Area, made to fail")
        self.assertEqual(checks["holdout_probe_traps"]["summary"], "a holdout probe of Mod/Area, made to trap")
        self.assertEqual(checks["probe_rewritten"]["summary"], "Mod/Area/plain, rewritten")
        self.assertEqual(checks["probe_removed"]["summary"], "Mod/Area/plain, removed")
        self.assertEqual(checks["holdout_probe_rewritten"]["summary"], "a holdout probe of Mod/Area, rewritten")

    def test_a_ratchet_that_never_reports_a_violation_fails(self):
        verification = self.tree.healthy().verify(command=blind_command("ratchet_never_violated"))
        self.assertEqual(self.failing(verification), BROKEN_PROBE_NAMES)
        checks = self.checks(verification)
        self.assertEqual(checks["probe_rewritten"]["problems"], [
            "UNDETECTED: tools/conform --ratchet exits with status 0 though Mod/Area/plain was broken",
            "UNDETECTED: tools/conform --ratchet does not report Mod/Area/plain, and nothing else, as a violation (NO_GOLDEN)"])
        self.assertEqual(checks["probe_removed"]["problems"][1],
                         "UNDETECTED: tools/conform --ratchet does not report Mod/Area/plain, and nothing else, as a violation (MISSING)")
        self.assertEqual(checks["holdout_probe_rewritten"]["problems"][0],
                         "UNDETECTED: tools/conform --ratchet exits with status 0 though a holdout probe of Mod/Area was broken")
        self.assertFalse(verification.ok())

    def test_a_ratchet_blind_to_a_listed_probe_that_fails_or_traps_fails(self):
        """§2.3 item 4 itself: each result alone, and nothing else fails with it."""
        self.tree.healthy()
        for name, result, word, undetected in (("ratchet_blind_to_fail", "FAIL", "fail", ["holdout_probe_fails", "probe_fails"]),
                                               ("ratchet_blind_to_trap", "TRAP", "trap", ["holdout_probe_traps", "probe_traps"])):
            verification = self.tree.verify(command=blind_command(name))
            self.assertEqual(self.failing(verification), undetected, name)
            self.assertFalse(verification.ok(), name)
            checks = self.checks(verification)
            self.assertEqual(checks[undetected[1]]["problems"], [
                "UNDETECTED: tools/conform --ratchet exits with status 0 though Mod/Area/plain was broken",
                "UNDETECTED: tools/conform --ratchet does not report Mod/Area/plain, and nothing else, as a violation (%s)" % result], name)
            self.assertEqual(checks[undetected[0]]["problems"], [
                "UNDETECTED: tools/conform --ratchet exits with status 0 though a holdout probe of Mod/Area was broken",
                "UNDETECTED: tools/conform --ratchet does not report a holdout probe of Mod/Area, and nothing else, as a violation (%s)" % result], name)
            self.assertEqual(checks[undetected[1]]["summary"], "Mod/Area/plain, made to %s" % word, name)
            self.assertNotIn(SECRET, self.said(verification), name)

    def test_a_probe_made_to_fail_or_trap_keeps_its_source_and_gets_the_result_of_a_break(self):
        source = b"// probe Mod/Area/plain\n"
        self.tree.probe("Mod/Area/plain", INTEGERS)
        with open(self.tree.result_path("Mod/Area/plain"), "rb") as f:
            data = f.read()
        failing = compare.loads(verify.no_longer_passing("FAIL", (PUBLIC, "Mod/Area/plain"), source, data).decode())
        self.assertEqual([record["value"] for record in failing["records"]], [4])
        trapped = compare.loads(verify.no_longer_passing("TRAP", (PUBLIC, "Mod/Area/plain"), source, data).decode())
        self.assertEqual(trapped["status"], "trap")
        for document in (failing, trapped):
            self.assertEqual(document["source_sha256"], hashlib.sha256(source).hexdigest())

    def test_a_ratchet_that_is_violated_before_anything_is_broken_fails(self):
        verification = self.tree.healthy().verify(command=blind_command("ratchet_always_violated"))
        self.assertEqual(self.failing(verification), BROKEN_PROBE_NAMES)
        self.assertEqual(self.checks(verification)["probe_removed"]["problems"],
                         ["tools/conform --ratchet does not hold on the copy of the tree before any probe is broken"])

    def test_a_violation_must_name_the_broken_probe_and_no_other(self):
        self.tree.healthy()
        tree = verify.Tree(self.tree.root, self.tree.results)
        # Violated only once a probe is broken, and then by a probe that was not.
        stand_in = STAND_IN.replace("test_verify.BLIND[%r]()", "test_verify.blame_another(%r)")
        checks = verify.broken_probes(tree, [sys.executable, "-B", "-c", stand_in % (HERE, "Mod/Area/rich", CONFORM)])
        self.assertEqual([check["problems"] for check in checks], [
            ["UNDETECTED: tools/conform --ratchet does not report Mod/Area/plain, and nothing else, as a violation (NO_GOLDEN)"],
            ["UNDETECTED: tools/conform --ratchet does not report Mod/Area/plain, and nothing else, as a violation (MISSING)"],
            ["UNDETECTED: tools/conform --ratchet does not report a holdout probe of Mod/Area, and nothing else, as a violation (NO_GOLDEN)"],
            ["UNDETECTED: tools/conform --ratchet does not report Mod/Area/plain, and nothing else, as a violation (FAIL)"],
            ["UNDETECTED: tools/conform --ratchet does not report Mod/Area/plain, and nothing else, as a violation (TRAP)"],
            ["UNDETECTED: tools/conform --ratchet does not report a holdout probe of Mod/Area, and nothing else, as a violation (FAIL)"],
            ["UNDETECTED: tools/conform --ratchet does not report a holdout probe of Mod/Area, and nothing else, as a violation (TRAP)"]])

    def test_lists_that_are_not_the_passing_probes_prove_nothing(self):
        verification = self.tree.healthy().verify(command=blind_command("lists_not_written"))
        self.assertEqual(self.failing(verification), BROKEN_PROBE_NAMES)
        self.assertEqual(self.checks(verification)["probe_rewritten"]["problems"],
                         ["the lists of passing probes tools/conform wrote for the copy of the tree are not the probes that pass"])

    def test_without_a_passing_holdout_probe_the_holdout_half_is_not_proven(self):
        self.tree.probe("Mod/Area/rich")
        verification = self.tree.verify()
        self.assertEqual(self.failing(verification), ["holdout_probe_fails", "holdout_probe_rewritten", "holdout_probe_traps"])
        self.assertEqual(self.checks(verification)["holdout_probe_rewritten"]["problems"], ["not proven: no holdout probe passes, so there is none to break"])
        self.assertFalse(verification.ok())

    def test_the_lists_of_the_tree_itself_are_neither_read_nor_written(self):
        """The copy gets the lists the comparator writes for it: a tree whose own lists are
        missing, or name a probe that fails, is verified all the same and is left as it was."""
        self.tree.healthy()
        self.tree.write(self.tree.path(*judge.PASSING_FILES[PUBLIC]), "Mod/Area/differs\n")
        before = self.tree.files()
        verification = self.tree.verify()
        self.assertEqual(self.failing(verification), [])
        self.assertEqual(self.tree.files(), before)


def blame_another(probe_id):
    def alter(report):
        if report.ratchet:
            report.ratchet[:] = [{"id": probe_id, "set": PUBLIC, "result": "FAIL", "details": []}]
    return blind_ratchet(alter)


# ---- (a) ----

class MacRuns(Case):
    def mac(self, strict=True):
        verification = self.tree.verify(strict=strict)
        return verification, self.checks(verification)["mac_runs"]

    def test_every_probe_with_the_golden_of_its_source_agreed(self):
        verification, check = self.mac()
        self.tree.healthy()
        verification, check = self.mac()
        self.assertTrue(check["holds"])
        self.assertEqual(check["summary"], "3 public and 2 holdout probes have the golden of three agreeing runs, of 3 public and 2 holdout")

    def test_a_tree_without_probes_proves_nothing(self):
        verification, check = self.mac()
        self.assertEqual(check["problems"], ["the tree has no probe, so nothing was run on the Mac"])
        self.assertFalse(verification.ok())

    def test_a_quarantined_probe_did_not_agree(self):
        self.tree.healthy()
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "Mod/Area/plain oracle: 3 runs did not agree\nMod/Other/%s oracle: 3 runs did not agree\n" % SECRET)
        verification, check = self.mac()
        self.assertEqual(check["problems"], ["1 public and 1 holdout probes are quarantined, because their three runs did not agree: "
                                             "Mod/Area/plain, 1 holdout probes of Mod/Other"])
        self.assertEqual(check["summary"], "2 public and 1 holdout probes have the golden of three agreeing runs, of 3 public and 2 holdout")
        self.assertFalse(verification.ok())
        self.assertNotIn(SECRET, self.said(verification))

    def test_a_probe_without_a_golden_of_its_source_is_not_known_to_agree(self):
        self.tree.healthy()
        self.tree.probe("Mod/Area/new", golden=False)
        self.tree.probe("Mod/Other/held_new", kind=HOLDOUT, golden=False)
        with open(self.tree.path(*verify.source_parts(PUBLIC, "Mod/Area/plain")), "a") as f:
            f.write("// edited after the oracle ran\n")
        verification, check = self.mac()
        self.assertEqual(check["problems"], ["2 public and 1 holdout probes have no golden of their source as it is, so no three runs of it are known to agree: "
                                             "Mod/Area/new, Mod/Area/plain, 1 holdout probes of Mod/Other"])
        self.assertFalse(verification.ok())
        self.assertNotIn("held_new", self.said(verification))

    def test_a_golden_that_cannot_be_used_is_no_proof(self):
        self.tree.healthy()
        self.tree.probe("Mod/Area/empty")
        self.tree.write(self.tree.golden_path("Mod/Area/empty"), self.tree.document("Mod/Area/empty", PUBLIC, ()))
        self.tree.probe("Mod/Area/crashed")
        self.tree.write(self.tree.golden_path("Mod/Area/crashed"), self.tree.document("Mod/Area/crashed", PUBLIC, RICH, status="crash"))
        self.tree.probe("Mod/Area/other")
        self.tree.write(self.tree.golden_path("Mod/Area/other"), self.tree.document("Mod/Area/rich", PUBLIC, RICH))
        self.tree.probe("Mod/Area/garbage")
        self.tree.write(self.tree.golden_path("Mod/Area/garbage"), "{")
        self.tree.probe("Mod/Area/linked")
        os.remove(self.tree.golden_path("Mod/Area/linked"))
        os.symlink(self.tree.golden_path("Mod/Area/rich"), self.tree.golden_path("Mod/Area/linked"))
        self.tree.probe("Mod/Area/directory")
        os.remove(self.tree.golden_path("Mod/Area/directory"))
        os.mkdir(self.tree.golden_path("Mod/Area/directory"))
        self.tree.probe("Mod/Area/cased")
        self.tree.write(self.tree.golden_path("Mod/Area/CASED"), "{}")
        self.tree.write(self.tree.golden_path("Mod/Area/" + SECRET, HOLDOUT), "[]")
        verification, check = self.mac()
        self.assertEqual(check["problems"], ["7 public and 1 holdout probes have a golden that cannot be used: Mod/Area/cased, Mod/Area/crashed, "
                                             "Mod/Area/directory, Mod/Area/empty, Mod/Area/garbage, Mod/Area/linked, Mod/Area/other, 1 holdout probes of Mod/Area"])
        self.assertNotIn(SECRET, self.said(verification))

    def test_it_decides_only_a_strict_verification(self):
        self.tree.healthy()
        self.tree.probe("Mod/Area/new", golden=False)
        strict, _ = self.mac()
        self.assertEqual(self.failing(strict), ["mac_runs"])
        self.assertFalse(strict.ok())
        self.assertFalse(strict.as_json()["ok"])
        self.assertIn("VERIFY (a) all probes agree over 3 runs on the Mac: FAILS", self.said(strict))
        lenient, check = self.mac(strict=False)
        self.assertEqual(self.failing(lenient), ["mac_runs"])
        self.assertTrue(lenient.ok())
        self.assertTrue(lenient.as_json()["ok"])
        self.assertIn("VERIFY (a) all probes agree over 3 runs on the Mac: does not hold (it does not decide this run)", self.said(lenient))
        self.assertIn("conform: the verification of the judges holds", lenient.lines())

    def test_more_probes_than_can_be_named_are_counted(self):
        for index in range(verify.MAX_NAMED + 3):
            self.tree.probe("Mod/Area/p%02d" % index, golden=False)
        _, check = self.mac()
        self.assertTrue(check["problems"][0].endswith("Mod/Area/p08, Mod/Area/p09, 3 more public probes"), check["problems"])


# ---- what it writes, and what stops it ----

class Files(Case):
    def test_a_moved_holdout_probe_is_verified_without_naming_it(self):
        self.tree.healthy()
        probe = "Mod/Area/" + SECRET
        os.remove(self.tree.path(*verify.source_parts(HOLDOUT, probe)))
        self.tree.probe(probe)
        self.tree.write(self.tree.path(*judge.PASSING_FILES[HOLDOUT]), probe + "\n")
        verification = self.tree.verify()
        self.assertTrue(verification.ok(), self.said(verification))
        self.assertNotIn(SECRET, self.said(verification))

    def test_everything_is_written_below_a_closed_path_and_removed_again(self):
        self.tree.healthy()
        before = self.tree.files()
        written = []
        real = verify.write
        verify.write = lambda base, parts, data: written.append(os.path.join(base, *parts)) or real(base, parts, data)
        self.addCleanup(setattr, verify, "write", real)
        verification = self.tree.verify()
        closed = self.tree.path(".build", "conform", "conformance", "holdout", "verification") + os.sep
        self.assertGreater(len(written), 50)
        self.assertEqual([path for path in written if not path.startswith(closed)], [])
        self.assertTrue(any(SECRET in path for path in written))
        self.assertFalse(os.path.lexists(closed))
        self.assertEqual(self.tree.files(), before)
        self.assertNotIn(SECRET, self.said(verification))

    def test_nothing_of_a_holdout_probe_is_said_when_it_goes_undetected(self):
        self.tree.healthy()
        for name in ("boolean_inverted", "ratchet_never_violated", "lists_not_written"):
            self.assertNotIn(SECRET, self.said(self.tree.verify(command=blind_command(name))), name)
        self.blinded("crash")
        verification = self.tree.verify()
        self.assertEqual(self.failing(verification), ["crash"])
        self.assertNotIn(SECRET, self.said(verification))

    def test_what_an_earlier_verification_left_is_replaced(self):
        self.tree.healthy()
        left = self.tree.path(*(verify.WORK + ("broken", "Mod", "Area", "plain.json")))
        self.tree.write(left, self.tree.document("Mod/Area/plain", PUBLIC, (("count", "4"),)))
        stale = self.tree.path(*(verify.WORK + ("tree", "conformance", "PASSING.txt")))
        self.tree.write(stale, "Mod/Area/differs\n")
        self.assertEqual(self.failing(self.tree.verify()), [])
        self.assertFalse(os.path.lexists(self.tree.path(*verify.WORK)))

    def test_a_verification_that_writes_nothing_removes_nothing(self):
        """Nothing passes, so nothing is broken and nothing written: the directory may be that
        of another verification, at work under the lock of a run."""
        self.tree.probe("Mod/Area/differs", INTEGERS, actual=(("count", "4"),))
        other = self.tree.path(*(verify.WORK + ("broken", "Mod", "Area", "plain.json")))
        self.tree.write(other, "{}")
        self.assertFalse(self.tree.verify().ok())
        self.assertTrue(os.path.exists(other))

    def test_something_in_the_way_of_its_directory_stops_it(self):
        self.tree.healthy()
        elsewhere = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, elsewhere)
        for depth in range(1, len(verify.WORK) + 1):
            for make in (lambda path: os.symlink(elsewhere, path), lambda path: self.tree.write(path, "")):
                top = self.tree.path(".build")
                if os.path.lexists(top):
                    shutil.rmtree(top) if os.path.isdir(top) and not os.path.islink(top) else os.remove(top)
                path = self.tree.path(*verify.WORK[:depth])
                os.makedirs(os.path.dirname(path), exist_ok=True)
                make(path)
                with self.assertRaises(verify.VerifyError) as stopped:
                    self.tree.verify()
                self.assertIn("where the verification keeps a directory; remove it", str(stopped.exception))
                self.assertIn(os.path.join(*verify.WORK[:depth]), str(stopped.exception))
                self.assertEqual(os.listdir(elsewhere), [])
                self.assertTrue(os.path.lexists(path))

    def test_a_command_that_gives_no_verdict_stops_it(self):
        self.tree.healthy()
        for code, expected in (("import sys; sys.stderr.write('conform: the tree\\ncannot be used'); sys.exit(2)",
                                "tools/conform ended with status 2 on the results of the break integer_off_by_one: conform: the tree cannot be used"),
                               ("import sys; sys.exit(3)", "tools/conform ended with status 3 on the results of the break integer_off_by_one: "),
                               ("print('not a report')", "tools/conform printed no report on the results of the break integer_off_by_one (status 0): "),
                               ("print('[]')", "tools/conform printed no report on the results of the break integer_off_by_one (status 0): "),
                               ("import sys; print('{}'); sys.exit(1)",
                                "tools/conform printed a report without its probes and areas on the results of the break integer_off_by_one")):
            with self.assertRaises(verify.VerifyError) as stopped:
                self.tree.verify(command=[sys.executable, "-c", code])
            self.assertEqual(str(stopped.exception), expected)
            self.assertFalse(os.path.lexists(self.tree.path(*verify.WORK)))
        with self.assertRaises(verify.VerifyError) as stopped:
            self.tree.verify(command=[self.tree.path("no", "such", "command")])
        self.assertIn("tools/conform could not be started on the results of the break integer_off_by_one", str(stopped.exception))
        real = verify.COMMAND_TIMEOUT
        verify.COMMAND_TIMEOUT = 0.2
        self.addCleanup(setattr, verify, "COMMAND_TIMEOUT", real)
        with self.assertRaises(verify.VerifyError) as stopped:
            self.tree.verify(command=[sys.executable, "-c", "import time; time.sleep(30)"])
        self.assertIn("tools/conform did not end within", str(stopped.exception))

    def test_a_tree_that_cannot_be_judged_is_not_verified(self):
        self.tree.healthy()
        with self.assertRaises(judge.ConformError):
            verify.run(self.tree.root, self.tree.path("no", "results"), True)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "not an id\n")
        with self.assertRaises(judge.ConformError):
            self.tree.verify()
        os.remove(self.tree.path(*judge.QUARANTINE_FILE))
        shutil.rmtree(self.tree.path(*judge.PROBE_DIRS[HOLDOUT]))
        with self.assertRaises(judge.ConformError):
            self.tree.verify()


# ---- tools/conform ----

class Command(Case):
    def conform(self, *arguments):
        import subprocess
        done = subprocess.run([sys.executable, "-B", CONFORM] + list(arguments), text=True, capture_output=True)
        self.assertNotIn("Traceback", done.stderr)
        return done.returncode, done.stdout, done.stderr

    def load(self):
        import importlib.machinery
        import importlib.util
        loader = importlib.machinery.SourceFileLoader("conform_for_verification", CONFORM)
        command = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_for_verification", loader))
        loader.exec_module(command)
        return command

    def call(self, arguments, outcome="session", verified=None):
        """Exit status, output, and calls of tools/conform as `make check` runs it, with a runner
        that only hands over the tree's results, and the judge, the verification and the list of
        target areas sent to the tree made here in place of the repository."""
        command = self.load()
        calls = []
        tree = self.tree

        class Stand:
            def __init__(self, root):
                pass

            def run(self, **options):
                calls.append(("run", options["prefix"], options["kinds"]))
                if isinstance(outcome, BaseException):
                    raise outcome
                return runner.Session(tree.results, None)

        real_judge, real_verify, real_runner = judge.run, verify.run, runner.Runner

        def judging(root, **options):
            calls.append(("judge", options["mode"]))
            return real_judge(tree.root if root == verify.REPO else root, **options)

        def verifying(root, results, strict, command=None):
            calls.append(("verify", root, results, strict))
            if isinstance(verified, BaseException):
                raise verified
            return real_verify(tree.root, results, strict, command=verified)

        runner.Runner, judge.run, verify.run, command.selftest = Stand, judging, verifying, lambda: 0
        # The list of the areas built for the Nashi target and its history are the made tree's
        # too, which lists none: the repository's own list would send the run to its two runners.
        real_listed, real_history = command.read_target_areas, command.lines_of_history
        command.read_target_areas = lambda root, required=False: real_listed(tree.root if root == verify.REPO else root, required)
        command.lines_of_history = lambda root: real_history(tree.root if root == verify.REPO else root)
        old = sys.argv
        sys.argv = ["conform"] + arguments
        out, errors = io.StringIO(), io.StringIO()
        try:
            with contextlib.redirect_stdout(out), contextlib.redirect_stderr(errors):
                status = command.main()
        finally:
            sys.argv = old
            runner.Runner, judge.run, verify.run = real_runner, real_judge, real_verify
        return status, out.getvalue(), errors.getvalue(), calls

    def test_verify_judges_on_a_tree(self):
        self.tree.healthy()
        before = self.tree.files()
        status, out, errors = self.conform("--verify-judges", "--root", self.tree.root, "--results", self.tree.results)
        self.assertEqual((status, errors), (0, ""))
        lines = out.splitlines()
        self.assertEqual(len(lines), 20)
        self.assertEqual(lines[0], "VERIFY (a) all probes agree over 3 runs on the Mac: holds "
                                   "[3 public and 2 holdout probes have the golden of three agreeing runs, of 3 public and 2 holdout]")
        self.assertEqual(lines[1], "VERIFY (b) a count or an index is one too large (the first recorded integer plus one) is FAIL: holds "
                                   "[2 public and 2 holdout passing probes broken]")
        self.assertEqual(lines[11], "VERIFY (b) an API is left as nashiUnimplemented (the runner's document of a trap) is TRAP: holds "
                                    "[2 public and 2 holdout passing probes broken]")
        self.assertEqual(lines[12], "VERIFY (c) a public probe listed as passing is rewritten: a ratchet violation: holds [Mod/Area/plain, rewritten]")
        self.assertEqual(lines[15], "VERIFY (c) a public probe listed as passing now fails: a ratchet violation: holds [Mod/Area/plain, made to fail]")
        self.assertEqual(lines[18], "VERIFY (c) a holdout probe listed as passing now traps: a ratchet violation: holds [a holdout probe of Mod/Area, made to trap]")
        self.assertEqual(lines[19], "conform: the verification of the judges holds")
        self.assertEqual(sum(1 for line in lines if line.startswith("VERIFY (b) ") and line.split(": holds [")[0].endswith(" is FAIL")), 10)
        self.assertNotIn(SECRET, out)
        self.assertEqual(self.tree.files(), before)

    def test_verify_judges_is_strict_about_the_mac_runs(self):
        self.tree.healthy()
        self.tree.probe("Mod/Area/new", golden=False)
        status, out, errors = self.conform("--verify-judges", "--json", "--root", self.tree.root, "--results", self.tree.results)
        self.assertEqual(status, 1)
        report = json.loads(out)
        self.assertEqual((report["ok"], report["mode"], report["verification"]["ok"], report["verification"]["strict"]), (False, "verify", False, True))
        self.assertEqual([(check["part"], check["name"]) for check in report["verification"]["checks"] if not check["holds"]], [("a", "mac_runs")])
        self.assertEqual([check["part"] for check in report["verification"]["checks"]], ["a"] + ["b"] * 11 + ["c"] * 7)

    def test_verify_judges_reads_the_results_the_tree_keeps(self):
        self.tree.healthy()
        os.makedirs(self.tree.path(".build", "conform"))
        os.rename(self.tree.results, self.tree.path(*judge.DEFAULT_RESULTS))
        status, out, errors = self.conform("--verify-judges", "--root", self.tree.root)
        self.assertEqual((status, errors), (0, ""))
        shutil.rmtree(self.tree.path(*judge.DEFAULT_RESULTS))
        status, out, errors = self.conform("--verify-judges", "--root", self.tree.root)
        self.assertEqual((status, out), (2, ""))
        self.assertIn("does not exist", errors)

    def test_verify_judges_takes_no_part_of_the_tree_and_no_other_mode(self):
        for arguments in (["--filter", "Mod"], ["--holdout"], ["--baseline"], ["--ratchet"], ["--gate"], ["--selftest"]):
            status, out, errors = self.conform("--verify-judges", "--root", self.tree.root, *arguments)
            self.assertEqual((status, out), (2, ""), arguments)

    def test_make_check_verifies_the_judges_on_the_results_of_its_run(self):
        self.tree.healthy()
        status, out, errors, calls = self.call(["--ratchet"])
        self.assertEqual(calls, [("run", None, (runner.PUBLIC, runner.HOLDOUT)), ("judge", "ratchet"), ("verify", verify.REPO, self.tree.results, False)])
        self.assertEqual((status, errors), (0, ""))
        self.assertIn("conform: ratchet ok (0 probes listed)\nVERIFY (a) ", out)
        self.assertTrue(out.endswith("conform: the verification of the judges holds\n"))

    def test_make_check_fails_when_a_judge_does_not_detect_a_break(self):
        self.tree.healthy()
        for name, undetected in (("float_imprecise", ["float_imprecise"]), ("ratchet_never_violated", BROKEN_PROBE_NAMES),
                                 ("ratchet_blind_to_fail", ["holdout_probe_fails", "probe_fails"])):
            status, out, errors, calls = self.call(["--ratchet", "--json"], verified=blind_command(name))
            self.assertEqual(status, 1, name)
            report = json.loads(out)
            self.assertEqual((report["ok"], report["mode"], report["ratchet"]["probes"]), (False, "ratchet", []))
            self.assertEqual(sorted(check["name"] for check in report["verification"]["checks"] if not check["holds"]), undetected)
        status, out, errors, calls = self.call(["--ratchet"], verified=blind_command("crash"))
        self.assertEqual(status, 1)
        self.assertIn("conform: ratchet ok (0 probes listed)\n", out)
        self.assertIn("    UNDETECTED: tools/conform does not report the public probes as broken: Mod/Area/plain, Mod/Area/rich\n", out)
        self.assertTrue(out.endswith("conform: the verification of the judges fails\n"))

    def test_make_check_does_not_wait_for_the_oracle(self):
        """A probe without a golden, or quarantined, is a state §7.2 defines; (a) decides only --verify-judges."""
        self.tree.healthy()
        self.tree.probe("Mod/Area/new", golden=False)
        status, out, errors, calls = self.call(["--ratchet"])
        self.assertEqual(status, 0)
        self.assertIn("VERIFY (a) all probes agree over 3 runs on the Mac: does not hold (it does not decide this run)", out)
        status, out, errors, calls = self.call(["--verify-judges"])
        self.assertEqual(status, 1)
        self.assertEqual(calls, [("run", None, (runner.PUBLIC, runner.HOLDOUT)), ("verify", verify.REPO, self.tree.results, True)])
        self.assertIn("VERIFY (a) all probes agree over 3 runs on the Mac: FAILS", out)

    def test_a_violated_ratchet_stays_violated_when_the_judges_are_verified(self):
        self.tree.healthy()
        self.tree.write(self.tree.path(*judge.PASSING_FILES[PUBLIC]), "Mod/Area/differs\n")
        status, out, errors, calls = self.call(["--ratchet"])
        self.assertEqual(status, 1)
        self.assertIn("RATCHET Mod/Area/differs is listed in PASSING.txt and is now FAIL", out)
        self.assertTrue(out.endswith("conform: the verification of the judges holds\n"))

    def test_a_verification_that_cannot_be_carried_out_has_its_own_status(self):
        self.tree.healthy()
        for arguments in (["--ratchet"], ["--verify-judges"], ["--ratchet", "--json"]):
            status, out, errors, calls = self.call(arguments, verified=verify.VerifyError("tools/conform ended with status 2 on\nthe copy"))
            self.assertEqual((status, out), (4, ""), arguments)
            self.assertEqual(errors, "conform: the verification of the judges could not be carried out: tools/conform ended with status 2 on\\u{a}the copy\n")
        status, out, errors, calls = self.call(["--ratchet"], verified=[sys.executable, "-c", "import sys; sys.exit(2)"])
        self.assertEqual((status, out), (4, ""))
        self.assertIn("could not be carried out: tools/conform ended with status 2 on the results of the break integer_off_by_one", errors)

    def test_only_a_run_of_its_own_is_verified(self):
        """With --root or --results the ratchet judges what it is given, as before; the other modes verify nothing."""
        self.tree.healthy()
        for arguments in (["--ratchet", "--root", self.tree.root], ["--ratchet", "--results", self.tree.results], [],
                          ["--holdout"], ["--gate", "--holdout", "--filter", "Mod/Area"]):
            status, out, errors, calls = self.call(arguments)
            self.assertEqual([call[0] for call in calls if call[0] == "verify"], [], arguments)
            self.assertNotIn("VERIFY", out, arguments)

    def test_a_run_that_stops_verifies_nothing(self):
        self.tree.healthy()
        for outcome, expected in ((runner.Stop(runner.FAILED, "the build daemon did not answer"), 3),
                                  (runner.TreeRefused("tools/gen-registry refuses the probe tree"), 2)):
            for arguments in (["--ratchet"], ["--verify-judges"]):
                status, out, errors, calls = self.call(arguments, outcome=outcome)
                self.assertEqual((status, out), (expected, ""), arguments)
                self.assertEqual([call[0] for call in calls if call[0] == "verify"], [], arguments)

    def test_the_selftest_runs_these_tests(self):
        import unittest.mock
        command = self.load()
        calls = []
        # The serial run; tools/comparator/test_conform.py (SelftestAtOnce) holds the runs made at once to the same order.
        with unittest.mock.patch.dict(os.environ, {command.SERIAL: "1"}), \
                unittest.mock.patch.object(command.subprocess, "run", lambda argv, **options: calls.append(argv[argv.index("-s") + 1])
                                           or unittest.mock.Mock(returncode=0 if len(calls) < 3 else 7)):
            self.assertEqual(command.selftest(), 7)
        self.assertEqual(calls[2], HERE)


if __name__ == "__main__":
    unittest.main()
