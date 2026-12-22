#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the differential fuzzers' machinery (PROMPT.md §7.7): fuzzlib.py (batches, records,
comparison, the fuzz run, the minimizer) against stand-ins for `tools/conform --fuzz` and
`harness/oracle-request`, and fuzzlinux.py (the Linux side, the regression cases, the self-check)
against the stand-ins of the Linux probe runner's own tests for the build gateway and the host.
What is expected is what fuzz/minimize/README.md says. No test builds or reaches the Mac; the real
generator and interpreter are checked by `tools/conform --fuzz <Module> --check`.

Run by `tools/conform --ratchet`, and so by `make check` in a full run.
"""
import importlib.machinery
import importlib.util
import io
import contextlib
import json
import os
import shutil
import stat
import subprocess
import sys
import tempfile
import threading
import tracemalloc
import unittest
import unittest.mock

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, os.path.dirname(HERE))
sys.path.insert(0, os.path.join(REPO, "conformance", "ProbeKit", "Linux"))
import fuzzlib  # noqa: E402
import fuzzlinux  # noqa: E402
import runner  # noqa: E402
import test_runner  # noqa: E402

# The stand-ins model a framework by one rule: a case records the values of its operations in
# order. On Linux the model has a bug: a sequence that holds both 3 and 7 records "bug" as well.
# An operation named `mac-crash`, `mac-hang`, or `mac-unstable` does that to the simulator's host,
# and `linux-crash` or `linux-trap` to the one on Linux.
CONFORM = r'''#!/usr/bin/env python3
import json, os, sys
state = os.environ["FAKE_FUZZ"]
args = sys.argv[1:]
with open(os.path.join(state, "conform.jsonl"), "a") as f:
    f.write(json.dumps(args) + "\n")
mode = open(os.path.join(state, "conform.mode")).read().strip() if os.path.exists(os.path.join(state, "conform.mode")) else ""
bug_values = (2, 8) if mode == "second-bug" else (3, 7)
if mode == "fail":
    sys.stderr.write("conform: tools/build did not answer\n")
    sys.exit(3)
module, output = args[args.index("--fuzz") + 1], args[args.index("--output") + 1]
if "--seeds" in args:
    start, count = int(args[args.index("--seeds") + 1]), int(args[args.index("--seeds") + 2])
    cases = [{"id": "s%d" % seed, "seed": seed, "class": "valid", "ops": [{"op": "send", "value": value} for value in range(seed % 10 + 1)]}
             for seed in range(start, start + count)]
    if mode == "other-ids":
        cases[0]["id"] = "t0"
else:
    cases = json.load(open(args[args.index("--input") + 1]))["cases"]
if mode == "large-document" and len(cases) > 300 or mode == "large-document-seed" and any(case["id"] == "s6" for case in cases):
    sys.stderr.write("conform: the host wrote for Model/Fuzz/Interpreter something that is not its result document: "
                     "the document is larger than 16777216 bytes\n")
    sys.exit(3)
outcomes = {}
for case in cases:
    values = [op.get("value", op["op"]) for op in case["ops"]]
    if "linux-crash" in values:
        outcomes[case["id"]] = {"status": "crash", "detail": "the host ended by signal 11"}
    elif "linux-trap" in values:
        outcomes[case["id"]] = {"status": "trap", "trap": "Fake.api()", "detail": "nashi: unimplemented API reached"}
    else:
        outcomes[case["id"]] = {"status": "ok", "record": {"kind": "value", "value": values + (["bug"] if mode != "fixed" and all(value in values for value in bug_values) else [])}}
if mode == "drop-outcome":
    outcomes.pop(cases[0]["id"])
with open(output, "w") as f:
    json.dump({"fuzz": 1, "module": module, "source_sha256": "a" * 64, "batch": {"fuzz": 1, "module": module, "cases": cases}, "cases": outcomes}, f)
    # Vary the JSON encoding size without changing any case or outcome.
    if mode == "large-result":
        f.write(" " * (18 * 1024 * len(cases)))
    elif mode == "large-seed" and any(case["id"] == "s6" for case in cases):
        f.write(" " * (16 * 1024 * 1024))
'''

ORACLE = r'''#!/usr/bin/env python3
import json, os, sys
state = os.environ["FAKE_FUZZ"]
args = sys.argv[1:]
relative = args[0]
mode = open(os.path.join(state, "oracle.mode")).read().strip() if os.path.exists(os.path.join(state, "oracle.mode")) else ""
cases = json.load(open(relative))["cases"]
with open(os.path.join(state, "oracle.jsonl"), "a") as f:
    f.write(json.dumps({"args": args, "ids": [case["id"] for case in cases]}) + "\n")
if mode == "unreachable":
    print(json.dumps({"id": "j", "ok": False, "queued": True, "error": "the Mac has been unreachable for 300s"}))
    sys.exit(6)
if mode == "refused":
    print(json.dumps({"ok": False, "exit": 2, "error": "the worktree is of another repository", "result": 1, "probes": []}))
    sys.exit(2)
fuzz = {"batch": relative, "module": "Model", "cached": False, "status": "golden", "detail": "", "document": None, "cases": {}}
values = {case["id"]: [op.get("value", op["op"]) for op in case["ops"]] for case in cases}
whole = [name for name in ("mac-hang", "mac-crash", "mac-unstable") if any(name in found for found in values.values())]
if mode == "build-error":
    fuzz.update(status="build_error", detail="Interpreter.swift:3:9: error: cannot find 'x' in scope")
elif mode in ("refusing", "outside", "outside-hang"):
    # The host ended outside every case: the outcome is the interpreter's own (oracle/OracleHost/README.md, "Input").
    fuzz.update(status="timeout" if mode == "outside-hang" else "crash",
                detail={"refusing": "OracleHost: start Model/Fuzz/Interpreter\nFatal error: NashiFuzz: unusable input: no NASHI_PROBE_INPUT\n",
                        "outside": "OracleHost: start Model/Fuzz/Interpreter\nNashiFuzz: case gone\nFatal error: after the cases",
                        "outside-hang": "the host did not finish in 120 s"}[mode])
elif whole and mode != "isolating":
    # More cases ended the host than one run isolates: the batch as a whole gets no document,
    # and the log ends in the case that ended the host last.
    last = [case["id"] for case in cases if whole[0] in values[case["id"]]][-1]
    fuzz.update(status={"mac-hang": "timeout", "mac-crash": "crash", "mac-unstable": "quarantined"}[whole[0]],
                detail="the batch got no document" if whole[0] == "mac-unstable" else "more cases ended the host than one run isolates; the last one:\nNashiFuzz: case %s\nFatal error" % last)
else:
    records = [{"key": "fuzz", "kind": "value", "value": {"cases": len(cases)}}]
    for case in cases:
        if "mac-crash" in values[case["id"]]:
            fuzz["cases"][case["id"]] = {"status": "crash", "detail": "Fatal error in the case"}
        else:
            records.append({"key": "case " + case["id"], "kind": "value", "value": values[case["id"]]})
    fuzz["document"] = json.dumps({"probe": "Model/Fuzz/Interpreter", "schema": 1, "source_sha256": "a" * 64, "screenshots": [], "records": records}) + "\n"
status = 0 if fuzz["status"] == "golden" else 1
print(json.dumps({"ok": status == 0, "exit": status, "error": None, "result": 1, "kind": "run", "oracle_env_sha256": "e" * 64, "probes": [], "fuzz": fuzz}))
sys.exit(status)
'''


def sends(*values):
    return [{"op": "send", "value": value} for value in values]


def ok(value):
    return {"status": "ok", "record": {"kind": "value", "value": value}}


class Documents(unittest.TestCase):
    def test_a_batch_is_what_the_readme_says(self):
        good = {"fuzz": 1, "module": "Combine", "cases": [{"id": "s1", "ops": [{"op": "send"}]}, {"id": "a.b-c_d", "ops": []}]}
        self.assertIs(fuzzlib.check_batch(good, "Combine"), good)
        for change in ({"fuzz": 2}, {"fuzz": True}, {"fuzz": 1.0}, {"module": "Other"}, {"module": 3}, {"cases": {}},
                       {"cases": [{"id": "s1", "ops": []}, {"id": "s1", "ops": []}]}, {"cases": [{"id": "", "ops": []}]},
                       {"cases": [{"id": "a/b", "ops": []}]}, {"cases": [{"id": "x" * 81, "ops": []}]}, {"cases": [{"id": "s1"}]},
                       {"cases": [{"id": "s1", "ops": [{"name": "map"}]}]}, {"cases": [{"id": "s1", "ops": ["send"]}]}, {"cases": ["s1"]}):
            with self.subTest(change=change), self.assertRaises(fuzzlib.Unusable):
                fuzzlib.check_batch(dict(good, **change), "Combine")
        with self.assertRaises(fuzzlib.Unusable):
            fuzzlib.check_batch([good], "Combine")

    def document(self, records):
        return json.dumps({"probe": "M/Fuzz/Interpreter", "schema": 1, "source_sha256": "0" * 64, "records": records}).encode()

    def test_the_records_of_a_document_are_its_cases_after_the_header(self):
        header = {"key": "fuzz", "kind": "value", "value": {"cases": 2}}
        records = fuzzlib.case_records(self.document([header, {"key": "case s1", "kind": "value", "value": ["a"]}, {"key": "case s2", "value": [2 ** 62]}]), "it")
        self.assertEqual(records, {"s1": {"kind": "value", "value": ["a"]}, "s2": {"kind": "value", "value": [2 ** 62]}})
        for bad in ([], [{"key": "case s1", "kind": "value", "value": 1}], [header, {"key": "other", "kind": "value", "value": 1}],
                    [header, {"key": "case a/b", "kind": "value", "value": 1}], [header, {"key": "case s1", "value": 1}, {"key": "case s1", "value": 1}],
                    [dict(header, value=3)]):
            with self.subTest(bad=bad), self.assertRaises(fuzzlib.Unusable):
                fuzzlib.case_records(self.document(bad), "it")
        for text in (b"not json", b'{"schema": 1, "records": [], "records": []}', b'{"schema": 1, "records": NaN}', b"\xff"):
            with self.subTest(text=text), self.assertRaises(fuzzlib.Unusable):
                fuzzlib.case_records(text, "it")

    def test_the_last_marker_names_the_case_a_host_ended_in(self):
        self.assertEqual(fuzzlib.last_case("ProbeHost: start X\nNashiFuzz: case s1\nvalue\n  NashiFuzz: case s2  \nFatal error"), "s2")
        self.assertIsNone(fuzzlib.last_case("ProbeHost: start X\nFatal error: NashiFuzz: unusable input"))

    def test_cases_are_compared_by_the_rules_of_the_comparator(self):
        self.assertEqual(fuzzlib.differences(ok(["value 1"]), ok(["value 1"])), [])
        self.assertNotEqual(fuzzlib.differences(ok(["value 1"]), ok(["value 2"])), [])
        self.assertNotEqual(fuzzlib.differences(ok(["value 1"]), ok(["value 1", "finished"])), [])
        # Integers match exactly, also beyond what a binary float holds; floats within 1e-6.
        self.assertEqual(fuzzlib.differences(ok(2 ** 62 + 1), ok(2 ** 62 + 1)), [])
        self.assertNotEqual(fuzzlib.differences(ok(2 ** 62 + 1), ok(2 ** 62)), [])
        self.assertNotEqual(fuzzlib.differences(ok(1), ok(1.0)), [])
        self.assertEqual(fuzzlib.differences(ok(0.5), ok(0.5000005)), [])
        self.assertNotEqual(fuzzlib.differences(ok(0.5), ok(0.50001)), [])
        self.assertNotEqual(fuzzlib.differences(ok(1), {"status": "ok", "record": {"kind": "color", "value": 1}}), [])
        ended = fuzzlib.differences(ok(1), {"status": "trap", "trap": "Publisher.map(_:)", "detail": "x"})
        self.assertEqual(len(ended), 1)
        self.assertIn("Publisher.map(_:)", ended[0])

    def test_a_finding_is_same_diff_simulator_crash_or_unstable(self):
        cases = [{"id": name, "ops": []} for name in ("a", "b", "c", "d", "e")]
        mac = {"a": ok(1), "b": ok(1), "c": {"status": "crash", "detail": "x"}, "d": {"status": "unstable", "detail": "x"}, "e": {"status": "timeout", "detail": "x"}}
        linux = {"a": ok(1), "b": ok(2), "c": ok(1), "d": ok(1), "e": {"status": "crash", "detail": "y"}}
        findings = fuzzlib.judge(cases, linux, mac)
        self.assertEqual([finding["result"] for finding in findings], ["same", "diff", "simulator_crash", "unstable", "simulator_crash"])
        self.assertEqual([bool(finding["differences"]) for finding in findings], [False, True, False, False, False])
        with self.assertRaises(fuzzlib.Failed):
            fuzzlib.judge(cases, linux, {key: value for key, value in mac.items() if key != "c"})
        with self.assertRaises(fuzzlib.Failed):
            fuzzlib.judge(cases, {key: value for key, value in linux.items() if key != "a"}, mac)


def reduce(ops, differs):
    """Runs one reduction to its end against a predicate; returns the sequence and what was tried."""
    reduction = fuzzlib.Reduction({"id": "x", "ops": list(ops)})
    asked = []
    for _ in range(1000):
        tried = reduction.candidates()
        if not tried:
            return reduction.ops, asked
        for candidate in tried:
            assert candidate != reduction.ops and tried.count(candidate) == 1
        asked += tried
        reduction.advance([differs(candidate) for candidate in tried])
    raise AssertionError("the reduction did not end")


class Minimizer(unittest.TestCase):
    def test_chunks_are_consecutive_and_as_equal_as_can_be(self):
        self.assertEqual(fuzzlib.chunks(list(range(7)), 3), [[0, 1, 2], [3, 4], [5, 6]])
        self.assertEqual(fuzzlib.chunks([1, 2], 2), [[1], [2]])
        self.assertEqual(fuzzlib.chunks([1], 1), [[1]])

    def test_two_operations_that_differ_together_are_what_is_left(self):
        for size in (2, 8, 20, 33):
            ops, _ = reduce(range(size) if size > 7 else [3, 7], lambda candidate: 3 in candidate and 7 in candidate)
            self.assertEqual(ops, [3, 7])

    def test_the_result_is_minimal_and_keeps_the_order(self):
        predicates = {
            "one": lambda c: 5 in c,
            "three apart": lambda c: {0, 9, 17} <= set(c),
            "order": lambda c: 4 in c and 11 in c and c.index(4) < c.index(11),
            "any two": lambda c: len(c) >= 2,
            "all": lambda c: len(c) == 18,
            "always": lambda c: True,
        }
        for name, differs in predicates.items():
            with self.subTest(name=name):
                ops, asked = reduce(range(18), differs)
                self.assertTrue(differs(ops) or name == "always" and ops == [])
                self.assertEqual(ops, sorted(ops))
                for index in range(len(ops)):  # 1-minimal: no single operation can be left out
                    self.assertFalse(differs(ops[:index] + ops[index + 1:]), ops)
                self.assertLess(len(asked), 400)

    def test_a_sequence_that_never_differs_again_is_kept_whole(self):
        ops, asked = reduce(range(6), lambda candidate: False)
        self.assertEqual(ops, list(range(6)))
        self.assertTrue(asked)

    def test_an_empty_sequence_and_a_single_operation_end_at_once(self):
        self.assertEqual(reduce([], lambda candidate: True)[0], [])
        self.assertEqual(reduce([1], lambda candidate: bool(candidate))[0], [1])
        self.assertEqual(reduce([1], lambda candidate: True), ([], [[]]))

    def test_cases_are_minimized_together_one_batch_a_round(self):
        batches = []

        def test(cases):
            batches.append([case["id"] for case in cases])
            findings = []
            for case in cases:
                values = [op["value"] for op in case["ops"]]
                differs = (3 in values and 7 in values) if case["id"].startswith("a.") else 12 in values
                findings.append({"id": case["id"], "case": case, "result": "diff" if differs else "same", "mark": values})
            return findings

        start = [{"id": name, "case": {"id": name, "ops": sends(*range(16))}, "result": "diff", "mark": "original"} for name in ("a", "b")]
        best = fuzzlib.minimize(start, test)
        self.assertEqual(best["a"]["mark"], [3, 7])
        self.assertEqual(best["b"]["mark"], [12])
        self.assertEqual(best["a"]["case"]["ops"], sends(3, 7))
        self.assertTrue(all(any(name.startswith("a.") for name in batch) for batch in batches[:3]))
        self.assertTrue(all(any(name.startswith("b.") for name in batch) for batch in batches[:3]))
        for batch in batches:
            self.assertEqual(len(batch), len(set(batch)))
            self.assertTrue(all(fuzzlib.CASE_ID.match(name) for name in batch))
        # A case that nothing reduces keeps the finding it came with.
        kept = fuzzlib.minimize([dict(start[0], id="c", case={"id": "c", "ops": sends(1, 2, 3)})], lambda cases: [
            {"id": case["id"], "case": case, "result": "same"} for case in cases])
        self.assertEqual(kept["c"]["mark"], "original")
        with self.assertRaises(fuzzlib.Failed):
            fuzzlib.minimize(start, lambda cases: [])


class SidesCase(unittest.TestCase):
    def setUp(self):
        self.root = os.path.realpath(tempfile.mkdtemp(prefix="nashi-fuzz-"))
        self.addCleanup(shutil.rmtree, self.root, True)
        self.state = os.path.join(self.root, "state")
        self.work = os.path.join(self.root, "work")
        os.makedirs(self.state)
        os.makedirs(self.work)
        for name, text in (("conform", CONFORM), ("oracle", ORACLE)):
            with open(os.path.join(self.root, name), "w") as f:
                f.write(text)
            os.chmod(os.path.join(self.root, name), 0o755)
        os.environ["FAKE_FUZZ"] = self.state
        self.addCleanup(os.environ.pop, "FAKE_FUZZ", None)
        self.sides = fuzzlib.Sides(self.root, "Model", self.work, conform=[os.path.join(self.root, "conform")], oracle=[os.path.join(self.root, "oracle")])

    def mode(self, name, value):
        with open(os.path.join(self.state, name + ".mode"), "w") as f:
            f.write(value)

    def lines(self, name):
        try:
            with open(os.path.join(self.state, name + ".jsonl")) as f:
                return [json.loads(line) for line in f]
        except FileNotFoundError:
            return []

    def batches(self):
        directory = os.path.join(self.root, "fuzz", "Model", "batches")
        return sorted(os.listdir(directory)) if os.path.isdir(directory) else []


class BothSides(SidesCase):
    def test_a_batch_is_run_on_both_sides_and_judged_case_by_case(self):
        cases = [{"id": "a", "ops": sends(1, 2)}, {"id": "b", "ops": sends(3, 5, 7)}, {"id": "c", "ops": sends(1) + [{"op": "linux-trap"}]}]
        findings = self.sides.both("one", cases=cases)
        self.assertEqual([(finding["id"], finding["result"]) for finding in findings], [("a", "same"), ("b", "diff"), ("c", "diff")])
        self.assertEqual(findings[1]["mac"], ok([3, 5, 7]))
        self.assertEqual(findings[1]["linux"], ok([3, 5, 7, "bug"]))
        self.assertEqual(self.sides.interpreter, "a" * 64)
        self.assertEqual(self.sides.environment, "e" * 64)
        request = self.lines("oracle")[0]
        self.assertRegex(request["args"][0], r"\Afuzz/Model/batches/[0-9a-f]{40}\.json\Z")
        self.assertEqual(request["ids"], ["a", "b", "c"])
        self.assertEqual(self.batches(), [])  # the batch file goes when its result is there

    def test_generated_cases_are_those_the_linux_side_made_of_the_seeds(self):
        findings = self.sides.both("seeds", seeds=(8, 3))
        self.assertEqual([finding["id"] for finding in findings], ["s8", "s9", "s10"])
        self.assertEqual(self.lines("conform")[0][:5], ["--fuzz", "Model", "--output", os.path.join(self.work, "linux-seeds.json"), "--seeds"])
        self.assertEqual(self.lines("oracle")[0]["ids"], ["s8", "s9", "s10"])

    def test_a_linux_run_that_fails_is_no_verdict(self):
        for mode, said in (("fail", "status 3"), ("drop-outcome", "other cases")):
            with self.subTest(mode=mode):
                self.mode("conform", mode)
                with self.assertRaises(fuzzlib.Failed) as caught:
                    self.sides.both("x", cases=[{"id": "a", "ops": sends(1)}])
                self.assertIn(said, str(caught.exception))
                self.assertEqual(self.lines("oracle"), [])

    def test_a_case_that_ended_the_simulators_host_is_reported_as_that(self):
        self.mode("oracle", "isolating")
        cases = [{"id": "a", "ops": sends(1)}, {"id": "b", "ops": [{"op": "mac-crash"}]}, {"id": "c", "ops": sends(2)}]
        outcomes = self.sides.simulator(cases)
        self.assertEqual(outcomes["b"], {"status": "crash", "detail": "Fatal error in the case"})
        self.assertEqual(outcomes["a"], ok([1]))
        self.assertEqual(len(self.lines("oracle")), 1)
        self.assertEqual(fuzzlib.judge(cases, {name: ok([1]) for name in "abc"}, outcomes)[1]["result"], "simulator_crash")

    def test_a_batch_without_a_document_is_halved_until_the_case_stands_alone(self):
        for name, status in (("mac-crash", "crash"), ("mac-hang", "timeout"), ("mac-unstable", "unstable")):
            with self.subTest(name=name):
                cases = [{"id": "c%d" % index, "ops": sends(index)} for index in range(8)]
                cases[5]["ops"] = [{"op": name}]
                outcomes = self.sides.simulator(cases)
                self.assertEqual(outcomes["c5"]["status"], status)
                self.assertEqual({key: value for key, value in outcomes.items() if key != "c5"}, {"c%d" % index: ok([index]) for index in range(8) if index != 5})
        self.assertEqual(self.batches(), [])

    def test_a_simulator_host_that_ended_outside_every_case_is_a_failure_and_no_crash_of_a_case(self):
        cases = [{"id": "c%d" % index, "ops": sends(index)} for index in range(8)]
        for mode, said in (("refusing", "refused its input in the simulator: Fatal error: NashiFuzz: unusable input: no NASHI_PROBE_INPUT"),
                           ("outside", "ended (crash) in no case of the batch"), ("outside-hang", "ended (timeout) in no case of the batch")):
            for batch in (cases, cases[:1]):
                with self.subTest(mode=mode, cases=len(batch)):
                    self.mode("oracle", mode)
                    before = len(self.lines("oracle"))
                    with self.assertRaises(fuzzlib.Failed) as caught:
                        self.sides.simulator(batch)
                    self.assertIn(said, str(caught.exception))
                    self.assertEqual(len(self.lines("oracle")), before + 1)  # never halved
        self.assertEqual(self.batches(), [])

    def test_a_refusal_in_the_simulator_fails_the_run_command(self):
        FuzzRun.git_tree(self)
        self.mode("oracle", "refusing")
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            status = fuzzlib.main_run("Model", ["--seeds", "0", "7", "--work", self.work], self.root)
        self.assertEqual((status, out.getvalue()), (4, ""))
        self.assertIn("refused its input in the simulator", err.getvalue())
        self.assertEqual(len(self.lines("oracle")), 1)
        self.assertEqual([name for name in os.listdir(self.work) if name.startswith("batch-")], [])

    def test_an_unreachable_mac_keeps_the_batch_for_the_queued_job(self):
        self.mode("oracle", "unreachable")
        with self.assertRaises(fuzzlib.Unreachable):
            self.sides.simulator([{"id": "a", "ops": sends(1)}])
        self.assertEqual(len(self.batches()), 1)
        with open(os.path.join(self.root, self.lines("oracle")[0]["args"][0])) as f:
            self.assertEqual(json.load(f), {"fuzz": 1, "module": "Model", "cases": [{"id": "a", "ops": sends(1)}]})

    def test_an_oracle_that_does_not_run_the_batch_is_a_failure(self):
        for mode, said in (("refused", "another repository"), ("build-error", "does not build for the simulator")):
            with self.subTest(mode=mode):
                self.mode("oracle", mode)
                with self.assertRaises(fuzzlib.Failed) as caught:
                    self.sides.simulator([{"id": "a", "ops": sends(1)}])
                self.assertIn(said, str(caught.exception))
                self.assertEqual(self.batches(), [])


class FuzzRun(SidesCase):
    def run_seeds(self, first, last, size=4, signature="tree-1"):
        said = []
        return fuzzlib.run_seeds(self.sides, first, last, size, signature, said.append), said

    def test_the_run_counts_writes_the_diffs_and_names_what_ended_the_simulator(self):
        # The stand-in generator gives the seed s the operations 0...s mod 10: 3 and 7 from s7 on.
        summary, said = self.run_seeds(0, 9)
        self.assertEqual((summary["cases"], summary["same"], summary["diffs"]), (10, 7, 3))
        self.assertEqual(summary["seeds"], [0, 9])
        self.assertEqual(summary["diff_files"], ["work/diffs/s7.json", "work/diffs/s8.json", "work/diffs/s9.json"])
        self.assertEqual(summary["simulator_crashes"], [])
        self.assertTrue(summary["oracle_reachable"])
        self.assertEqual(len(self.lines("conform")), 3)  # 4 + 4 + 2 cases
        self.assertEqual(self.lines("conform")[2][-3:], ["--seeds", "8", "2"])
        with open(os.path.join(self.work, "diffs", "s7.json")) as f:
            diff = json.load(f)
        self.assertEqual(diff["case"]["ops"], sends(*range(8)))
        self.assertEqual(diff["mac"], ok(list(range(8))))
        self.assertEqual(diff["linux"], ok(list(range(8)) + ["bug"]))
        self.assertTrue(diff["differences"])
        self.assertEqual((diff["fuzz"], diff["module"], diff["interpreter_sha256"], diff["oracle_env_sha256"]), (1, "Model", "a" * 64, "e" * 64))
        self.assertEqual(sorted(os.listdir(os.path.join(self.work, "diffs"))), ["s7.json", "s8.json", "s9.json"])

    def test_a_batch_judged_on_the_same_tree_is_kept_and_on_another_judged_again(self):
        self.run_seeds(0, 7)
        calls = len(self.lines("conform"))
        summary, said = self.run_seeds(0, 7)
        self.assertEqual(len(self.lines("conform")), calls)
        self.assertEqual((summary["cases"], summary["diffs"], summary["diff_files"]), (8, 1, ["work/diffs/s7.json"]))
        self.assertTrue(all("kept" in line for line in said))
        # Another tree: nothing an earlier judgment left stands, a diff file included.
        stale = os.path.join(self.work, "diffs", "s2.json")
        shutil.copy(os.path.join(self.work, "diffs", "s7.json"), stale)
        summary, said = self.run_seeds(0, 7, signature="tree-2")
        self.assertEqual(len(self.lines("conform")), 2 * calls)
        self.assertFalse(os.path.exists(stale))
        self.assertEqual(summary["diff_files"], ["work/diffs/s7.json"])

    def test_the_generator_must_give_the_seeds_it_was_asked_for(self):
        self.mode("conform", "other-ids")
        with self.assertRaises(fuzzlib.Failed):
            self.run_seeds(0, 3)

    def test_default_batch_retries_large_linux_results_with_the_same_cases_and_outcomes(self):
        self.git_tree()
        args = ["--seeds", "0", "999", "--work", self.work]
        status, out, _ = self.command(fuzzlib.main_run, "Model", args, self.root)
        self.assertEqual(status, fuzzlib.EXIT_DIFFS)
        expected = json.loads(out)
        self.assertEqual((expected["cases"], expected["same"], expected["diffs"]), (1000, 700, 300))
        self.assertEqual([call[-3:] for call in self.lines("conform")], [["--seeds", "0", "1000"]])
        ids = ["s%d" % seed for seed in range(1000)]
        self.assertEqual([call["ids"] for call in self.lines("oracle")], [ids])
        with open(os.path.join(self.work, "batch-0-1000.json")) as f:
            expected_batch = json.load(f)
        with open(os.path.join(self.work, "linux-0-1000.json")) as f:
            expected_linux = json.load(f)
        shutil.rmtree(self.work)

        self.mode("conform", "large-result")
        status, out, _ = self.command(fuzzlib.main_run, "Model", args, self.root)
        self.assertEqual(status, fuzzlib.EXIT_DIFFS)
        self.assertEqual(json.loads(out), expected)
        self.assertEqual([call[-3:] for call in self.lines("conform")],
                         [["--seeds", "0", "1000"], ["--seeds", "0", "1000"],
                          ["--seeds", "0", "500"], ["--seeds", "500", "500"]])
        self.assertEqual([call["ids"] for call in self.lines("oracle")], [ids, ids[:500], ids[500:]])
        self.assertGreater(os.path.getsize(os.path.join(self.work, "linux-0-1000.json")), fuzzlib.MAX_FILE)
        cases, outcomes = [], {}
        for name in ("linux-0-500.json", "linux-500-500.json"):
            self.assertLessEqual(os.path.getsize(os.path.join(self.work, name)), fuzzlib.MAX_FILE)
            with open(os.path.join(self.work, name)) as f:
                part = json.load(f)
            cases.extend(part["batch"]["cases"])
            outcomes.update(part["cases"])
        self.assertEqual(cases, expected_linux["batch"]["cases"])
        self.assertEqual(outcomes, expected_linux["cases"])
        with open(os.path.join(self.work, "batch-0-1000.json")) as f:
            self.assertEqual(json.load(f), expected_batch)
        status, out, _ = self.command(fuzzlib.main_run, "Model", args, self.root)
        self.assertEqual(status, fuzzlib.EXIT_DIFFS)
        self.assertEqual(json.loads(out), expected)
        self.assertEqual(len(self.lines("conform")), 4)
        self.assertEqual(len(self.lines("oracle")), 3)

    def test_batch_is_split_when_the_linux_host_writes_too_large_a_document(self):
        self.git_tree()
        args = ["--seeds", "0", "999", "--work", self.work]
        status, out, _ = self.command(fuzzlib.main_run, "Model", args, self.root)
        self.assertEqual(status, fuzzlib.EXIT_DIFFS)
        expected = json.loads(out)
        with open(os.path.join(self.work, "batch-0-1000.json")) as f:
            expected_batch = json.load(f)
        shutil.rmtree(self.work)
        self.mode("conform", "large-document")
        status, out, _ = self.command(fuzzlib.main_run, "Model", args, self.root)
        self.assertEqual((status, json.loads(out)), (fuzzlib.EXIT_DIFFS, expected))
        self.assertEqual([call[-2:] for call in self.lines("conform")[1:]],
                         [["0", "1000"], ["0", "500"], ["0", "250"], ["250", "250"],
                          ["500", "500"], ["500", "250"], ["750", "250"]])
        ids = ["s%d" % seed for seed in range(1000)]
        self.assertEqual([call["ids"] for call in self.lines("oracle")[1:]], [ids[:250], ids[250:500], ids[500:750], ids[750:]])
        with open(os.path.join(self.work, "batch-0-1000.json")) as f:
            self.assertEqual(json.load(f), expected_batch)

    def test_single_seed_with_a_large_document_fails_the_run_with_its_seed(self):
        self.git_tree()
        self.mode("conform", "large-document-seed")
        status, out, err = self.command(fuzzlib.main_run, "Model",
                                        ["--seeds", "6", "7", "--work", self.work], self.root)
        self.assertEqual((status, out), (fuzzlib.EXIT_FAILED, ""))
        self.assertIn("seed 6 (s6): the document is larger than 16777216 bytes", err)
        self.assertEqual(self.lines("oracle"), [])

    def test_refusal_of_a_large_document_is_the_one_the_runner_words(self):
        path = os.path.join(self.work, "document.json")
        os.makedirs(self.work, exist_ok=True)
        with open(path, "wb") as f:
            f.write(b"x" * 9)
        with self.assertRaises(ValueError) as refusal:
            runner.read_regular(path, "the document", 8)
        with open(runner.__file__) as f:
            self.assertIn('"the host wrote for %s something that is not its result document: %s" % (current.shown(), error)', f.read())
        said = "conform: the host wrote for M/Fuzz/Interpreter something that is not its result document: %s"
        self.assertTrue(fuzzlib.LARGE_DOCUMENT.search(said % refusal.exception + "\n"))
        for other in ("the document is not JSON", "the document is larger than 8 bytes; and more"):
            self.assertFalse(fuzzlib.LARGE_DOCUMENT.search(said % other))

    def test_single_seed_with_a_large_linux_result_fails_the_run_with_its_seed(self):
        self.git_tree()
        self.mode("conform", "large-seed")
        status, out, err = self.command(fuzzlib.main_run, "Model",
                                        ["--seeds", "6", "7", "--work", self.work], self.root)
        self.assertEqual((status, out), (fuzzlib.EXIT_FAILED, ""))
        self.assertIn("seed 6 (s6): the result of tools/conform --fuzz is larger than 16 MiB", err)
        self.assertEqual([call[-3:] for call in self.lines("conform")],
                         [["--seeds", "6", "2"], ["--seeds", "6", "1"]])
        self.assertEqual(self.lines("oracle"), [])
        self.assertFalse(os.path.exists(os.path.join(self.work, "batch-6-2.json")))

    def test_repair_rerun_rejudges_diff_batches_on_unchanged_tree(self):
        self.git_tree()
        args = ["--seeds", "0", "7", "--batch", "4", "--work", self.work]
        signature = fuzzlib.tree_signature(self.root, "Model")
        status, out, _ = self.command(fuzzlib.main_run, "Model", args, self.root)
        self.assertEqual(status, 1)
        self.assertEqual(json.loads(out)["diff_files"], ["work/diffs/s7.json"])
        self.mode("conform", "fixed")
        self.assertEqual(fuzzlib.tree_signature(self.root, "Model"), signature)
        with unittest.mock.patch.dict(os.environ, {"NASHI_FUZZ_RECHECK_DIFFS": "1"}):
            status, out, err = self.command(fuzzlib.main_run, "Model", args, self.root)
        self.assertEqual(status, 0)
        summary = json.loads(out)
        self.assertEqual((summary["cases"], summary["same"], summary["diffs"], summary["diff_files"]), (8, 8, 0, []))
        self.assertEqual([call[-3:] for call in self.lines("conform")],
                         [["--seeds", "0", "4"], ["--seeds", "4", "4"], ["--seeds", "4", "4"]])
        self.assertEqual([call["ids"] for call in self.lines("oracle")],
                         [["s0", "s1", "s2", "s3"], ["s4", "s5", "s6", "s7"], ["s4", "s5", "s6", "s7"]])
        self.assertIn("batch 0-4: kept", err)
        self.assertIn("batch 4-4 had diffs; it is judged again", err)
        self.assertEqual(os.listdir(os.path.join(self.work, "diffs")), [])

    def command(self, function, *arguments):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            status = function(*arguments)
        return status, out.getvalue(), err.getvalue()

    def git_tree(self):
        """Makes the root a git work tree with the stand-ins where the commands look for them."""
        for relative, source in (("tools/conform", "conform"), ("harness/oracle-request", "oracle")):
            os.makedirs(os.path.dirname(os.path.join(self.root, relative)), exist_ok=True)
            shutil.copy(os.path.join(self.root, source), os.path.join(self.root, relative))
        with open(os.path.join(self.root, ".gitignore"), "w") as f:
            f.write("state/\nwork/\n.build/\n")
        environment = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
        for arguments in (["init", "-q"], ["add", "-A"], ["-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "core.hooksPath=/dev/null",
                                                        "commit", "-q", "-m", "base"]):
            subprocess.run(["git", "-C", self.root] + arguments, check=True, env=environment, stdout=subprocess.DEVNULL)

    def test_batches_overlap_and_leave_what_one_after_another_leaves(self):
        test, third, running = self, threading.Event(), threading.Lock()

        class Overlapping(fuzzlib.Sides):
            def linux(self, name, cases=None, seeds=None):
                test.assertTrue(running.acquire(blocking=False), "two Linux runs of one worktree at once")
                try:
                    if seeds[0] == 4:
                        third.set()
                    return super().linux(name, cases, seeds)
                finally:
                    running.release()

            def simulator(self, cases):
                # The first batch is answered only when the third has reached the Linux side.
                test.assertTrue(third.wait(60), "no batch begins while the simulator has another")
                return super().simulator(cases)

        self.git_tree()
        left = []
        for kind, at_once in ((fuzzlib.Sides, 1), (Overlapping, fuzzlib.BATCHES_AT_ONCE)):
            work = os.path.join(self.root, "work-%d" % at_once)
            sides = kind(self.root, "Model", work, conform=self.sides.conform, oracle=self.sides.oracle)
            said = []
            with unittest.mock.patch.object(fuzzlib, "BATCHES_AT_ONCE", at_once):
                summary = fuzzlib.run_seeds(sides, 0, 15, 2, "tree", said.append)
            files = {}
            for directory, _, names in os.walk(work):
                for name in names:
                    if not name.startswith("linux-"):
                        with open(os.path.join(directory, name)) as f:
                            files[os.path.relpath(os.path.join(directory, name), work)] = f.read()
            summary["diff_files"] = [os.path.basename(path) for path in summary["diff_files"]]
            left.append((summary, said, files))
        self.assertGreater(left[0][0]["diffs"], 0)
        self.assertEqual(left[0], left[1])

    def test_every_part_of_a_batch_is_run_on_linux_before_the_simulator_is_asked(self):
        steps = []

        class Noting(fuzzlib.Sides):
            def linux(self, name, cases=None, seeds=None):
                steps.append(("linux", seeds))
                return super().linux(name, cases, seeds)

            def simulator(self, cases):
                steps.append(("simulator", len(cases)))
                return super().simulator(cases)

        self.mode("conform", "large-result")
        sides = Noting(self.root, "Model", self.work, conform=self.sides.conform, oracle=self.sides.oracle)
        self.assertEqual(len(sides.both("0-1000", seeds=(0, 1000))), 1000)
        self.assertEqual(steps, [("linux", (0, 1000)), ("linux", (0, 500)), ("linux", (500, 500)), ("simulator", 500), ("simulator", 500)])

    def test_a_failed_batch_fails_the_run_and_keeps_the_batches_before_it(self):
        class Failing(fuzzlib.Sides):
            def simulator(self, cases):
                if cases[0]["id"] == "s4":
                    raise fuzzlib.Failed("the third batch")
                return super().simulator(cases)

        sides = Failing(self.root, "Model", self.work, conform=self.sides.conform, oracle=self.sides.oracle)
        with self.assertRaisesRegex(fuzzlib.Failed, "the third batch"):
            fuzzlib.run_seeds(sides, 0, 15, 2, "tree", lambda line: None)
        self.assertEqual(sorted(name for name in os.listdir(self.work) if name.startswith("batch-")), ["batch-0-2.json", "batch-2-2.json"])

    def test_a_count_that_was_too_large_is_not_run_again_by_a_later_batch(self):
        self.mode("conform", "large-result")
        with unittest.mock.patch.object(fuzzlib, "BATCHES_AT_ONCE", 1):
            summary = fuzzlib.run_seeds(self.sides, 0, 1999, 1000, "tree", lambda line: None)
        self.assertEqual(summary["cases"], 2000)
        self.assertEqual([call[-2:] for call in self.lines("conform")],
                         [["0", "1000"], ["0", "500"], ["500", "500"], ["1000", "500"], ["1500", "500"]])
        ids = ["s%d" % seed for seed in range(2000)]
        self.assertEqual([call["ids"] for call in self.lines("oracle")], [ids[n:n + 500] for n in range(0, 2000, 500)])

    def test_the_run_command_exits_by_what_it_found(self):
        self.git_tree()
        status, out, _ = self.command(fuzzlib.main_run, "Model", ["--seeds", "0", "5", "--batch", "3"], self.root)
        self.assertEqual(status, 0)
        self.assertEqual((json.loads(out)["cases"], json.loads(out)["diffs"]), (6, 0))
        self.assertTrue(os.path.isfile(os.path.join(self.root, ".build", "fuzz", "Model", "seeds-0-5", "batch-0-3.json")))
        status, out, _ = self.command(fuzzlib.main_run, "Model", ["--seeds", "5", "8", "--work", self.work], self.root)
        self.assertEqual(status, 1)
        self.assertEqual(json.loads(out)["diffs"], 2)
        self.mode("oracle", "unreachable")
        status, out, err = self.command(fuzzlib.main_run, "Model", ["--seeds", "20", "21"], self.root)
        self.assertEqual(status, 6)
        self.assertEqual(json.loads(out)["oracle_reachable"], False)
        self.mode("oracle", "")
        self.mode("conform", "fail")
        status, out, err = self.command(fuzzlib.main_run, "Model", ["--seeds", "30", "31"], self.root)
        self.assertEqual((status, out), (4, ""))
        self.assertIn("the Linux run failed", err)

    def test_run_refuses_record_only(self):
        err = io.StringIO()
        with contextlib.redirect_stderr(err), self.assertRaises(SystemExit) as caught:
            fuzzlib.main_run("Model", ["--seeds", "0", "9", "--record-only"], self.root)
        self.assertEqual(caught.exception.code, 2)
        self.assertIn("unrecognized arguments: --record-only", err.getvalue())
        self.assertEqual(self.lines("conform"), [])

    def test_run_reports_diff_paths_in_seed_order(self):
        self.git_tree()
        for last, status, seeds in ((6, 0, []), (9, 1, [7, 8, 9])):
            with self.subTest(last=last):
                status_found, out, _ = self.command(fuzzlib.main_run, "Model", ["--seeds", "0", str(last)], self.root)
                self.assertEqual(status_found, status)
                report = json.loads(out)
                self.assertNotIn("record_only", report)
                self.assertEqual(report["diff_files"],
                                 [f".build/fuzz/Model/seeds-0-{last}/diffs/s{seed}.json" for seed in seeds])

    def test_the_run_command_refuses_seeds_it_cannot_use(self):
        for arguments in (["--seeds", "5", "4"], ["--seeds", "-1", "4"], ["--seeds", "a", "4"], ["--seeds", "1"], [], ["--seeds", "1", "2", "--batch", "0"],
                          ["--seeds", "1", "2", "--batch", "1001"]):
            with self.subTest(arguments=arguments), self.assertRaises(SystemExit) as caught:
                self.command(fuzzlib.main_run, "Model", arguments, self.root)
            self.assertEqual(caught.exception.code, 2)
        self.assertEqual(self.lines("conform"), [])

    def test_the_tree_signature_follows_the_sources(self):
        self.git_tree()
        first = fuzzlib.tree_signature(self.root, "Model")
        self.assertEqual(first, fuzzlib.tree_signature(self.root, "Model"))
        os.makedirs(os.path.join(self.root, "Sources", "Model"))
        with open(os.path.join(self.root, "Sources", "Model", "a.swift"), "w") as f:
            f.write("one")
        second = fuzzlib.tree_signature(self.root, "Model")
        with open(os.path.join(self.root, "Sources", "Model", "a.swift"), "w") as f:
            f.write("two")
        third = fuzzlib.tree_signature(self.root, "Model")
        with open(os.path.join(self.root, "tools", "conform"), "a") as f:
            f.write("# changed\n")
        self.assertEqual(len({first, second, third, fuzzlib.tree_signature(self.root, "Model")}), 4)

    def test_a_commit_changes_the_tree_signature_unless_it_only_writes_documents(self):
        self.git_tree()

        def commit(path):
            full = os.path.join(self.root, path)
            os.makedirs(os.path.dirname(full), exist_ok=True)
            with open(full, "a") as f:
                f.write("changed\n")
            for arguments in (["add", "--", path], ["-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "-m", path]):
                subprocess.run(["git", "-C", self.root, *arguments], check=True)
            return fuzzlib.tree_signature(self.root, "Model")

        signatures = [fuzzlib.tree_signature(self.root, "Model")]
        for path in ("docs/spec/Model/Area.md", "NOTES.md"):
            with self.subTest(path=path):
                self.assertEqual(commit(path), signatures[0])
        for path in ("Sources/Model/a.swift", "Sources/Model/README.md", "harness/limited", "toolchain/versions", "Makefile", "Package.swift",
                     "conformance/ProbeKit/a.swift", "conformance/TARGET_AREAS.txt", "ThirdParty/a/b.c", "fuzz/Model/a.swift", "docsx/a"):
            signatures.append(commit(path))
        self.assertEqual(len(set(signatures)), 12)

    def diff_file(self, name, ops):
        path = os.path.join(self.root, name + ".diff.json")
        with open(path, "w") as f:
            json.dump({"fuzz": 1, "module": "Model", "case": {"id": name, "seed": 5, "class": "valid", "ops": ops}, "differences": ["old"]}, f)
        return path

    def test_the_minimizer_writes_the_smallest_case_with_what_the_simulator_recorded(self):
        differing = self.diff_file("s77", sends(*range(12)))
        gone = self.diff_file("s78", sends(1, 2))
        crashing = self.diff_file("s79", sends(3, 7) + [{"op": "mac-crash"}])
        self.git_tree()
        self.mode("oracle", "isolating")
        status, out, err = self.command(fuzzlib.main_minimize, ["--module", "Model", "--work", self.work, differing, gone, crashing], self.root)
        self.assertEqual(status, 0, err)
        self.assertEqual(json.loads(out), {"module": "Model", "regressions": ["conformance/regressions/Model/s77.json"], "not_differing": ["s78", "s79"]})
        with open(os.path.join(self.root, "conformance", "regressions", "Model", "s77.json")) as f:
            regression = json.load(f)
        self.assertEqual(regression["regression"], 1)
        self.assertEqual(regression["module"], "Model")
        self.assertEqual(regression["case"], {"id": "s77", "ops": sends(3, 7)})
        self.assertEqual(regression["expected"], {"kind": "value", "value": [3, 7]})
        self.assertEqual(regression["linux"], ok([3, 7, "bug"]))
        self.assertTrue(regression["differences"])
        self.assertEqual(regression["origin"], {"id": "s77", "seed": 5, "class": "valid"})
        self.assertEqual((regression["origin_ops"], regression["interpreter_sha256"], regression["oracle_env_sha256"]), (12, "a" * 64, "e" * 64))
        self.assertEqual(os.listdir(os.path.join(self.root, "conformance", "regressions", "Model")), ["s77.json"])
        # What the minimizer wrote is a regression case as the Linux side reads it.
        self.assertEqual(set(fuzzlinux.regression_modules(self.root)["Model"]), {"s77"})

    def test_two_differences_from_one_seed_keep_both_regression_cases(self):
        name = "s" * 60
        differing = self.diff_file(name, sends(*range(10)))
        self.git_tree()
        args = ["--module", "Model", "--work", self.work, differing]
        directory = os.path.join(self.root, "conformance", "regressions", "Model")
        first = os.path.join(directory, name + ".json")
        second = os.path.join(directory, name + ".2.json")
        status, out, err = self.command(fuzzlib.main_minimize, args, self.root)
        self.assertEqual(status, 0, err)
        self.assertEqual(json.loads(out)["regressions"], [os.path.relpath(first, self.root)])
        old_bytes = fuzzlib.read_regular(first, first)
        old_case = json.loads(old_bytes)["case"]
        self.assertEqual(old_case["ops"], sends(3, 7))

        self.mode("conform", "second-bug")
        self.assertEqual(self.sides.both("old", cases=[old_case])[0]["result"], "same")
        status, out, err = self.command(fuzzlib.main_minimize, args, self.root)
        self.assertEqual(status, 0, err)
        self.assertEqual(json.loads(out)["regressions"], [os.path.relpath(second, self.root)])
        self.assertEqual(fuzzlib.read_regular(first, first), old_bytes)
        new_bytes = fuzzlib.read_regular(second, second)
        new_case = json.loads(new_bytes)
        self.assertEqual(new_case["case"], {"id": name + ".2", "ops": sends(2, 8)})
        self.assertEqual(new_case["origin"]["id"], name)
        self.assertEqual(new_case["expected"], {"kind": "value", "value": [2, 8]})
        self.assertEqual(set(fuzzlinux.regression_modules(self.root)["Model"]), {name, name + ".2"})

        # Retrying the same minimization reuses the second assertion without modifying either file.
        status, out, err = self.command(fuzzlib.main_minimize, args, self.root)
        self.assertEqual(status, 0, err)
        self.assertEqual(json.loads(out)["regressions"], [os.path.relpath(second, self.root)])
        self.assertEqual(fuzzlib.read_regular(first, first), old_bytes)
        self.assertEqual(fuzzlib.read_regular(second, second), new_bytes)
        self.assertEqual(sorted(os.listdir(directory)), sorted([name + ".json", name + ".2.json"]))

    def test_regression_name_collision_preserves_case_and_hidden_entries(self):
        def document(name):
            return {"regression": 1, "module": "Model", "case": {"id": name, "ops": sends(3, 7)},
                    "expected": {"kind": "value", "value": [3, 7]}, "origin": {"id": name}}

        first = fuzzlib.save_regression(self.root, document("S1"))
        directory = os.path.dirname(first)
        hidden = os.path.join(directory, ".kept")
        fuzzlib.write_file(hidden, b"keep")
        first_bytes = fuzzlib.read_regular(first, first)
        second = fuzzlib.save_regression(self.root, document("s1"))
        self.assertEqual(os.path.basename(second), "s1.2.json")
        self.assertEqual(fuzzlib.read_regular(first, first), first_bytes)
        self.assertEqual(fuzzlib.read_regular(hidden, hidden), b"keep")
        self.assertEqual(set(fuzzlinux.regression_modules(self.root)["Model"]), {"S1", "s1.2"})
        # A separate origin can itself have a name that resembles a suffixed regression id.
        third = fuzzlib.save_regression(self.root, document("s1.2"))
        self.assertEqual(os.path.basename(third), "s1.2.2.json")
        self.assertEqual(set(fuzzlinux.regression_modules(self.root)["Model"]), {"S1", "s1.2", "s1.2.2"})

    def test_regression_collision_refuses_invalid_existing_entries(self):
        directory = os.path.join(self.root, "conformance", "regressions", "Model")
        os.makedirs(directory)
        document = {"regression": 1, "module": "Model", "case": {"id": "s1", "ops": sends(3, 7)},
                    "expected": {"kind": "value", "value": [3, 7]}, "origin": {"id": "s1"}}
        path = os.path.join(directory, "s1.json")
        target = os.path.join(self.root, "target")
        fuzzlib.write_file(target, b"keep")
        for kind, create in (("malformed", lambda: fuzzlib.write_file(path, b"{")),
                             ("directory", lambda: os.mkdir(path)),
                             ("symlink", lambda: os.symlink(target, path)),
                             ("fifo", lambda: os.mkfifo(path))):
            with self.subTest(kind=kind):
                create()
                before = os.lstat(path)
                with self.assertRaises(fuzzlib.Unusable):
                    fuzzlib.save_regression(self.root, document)
                after = os.lstat(path)
                self.assertEqual((after.st_mode, after.st_ino), (before.st_mode, before.st_ino))
                self.assertEqual(os.listdir(directory), ["s1.json"])
                self.assertEqual(fuzzlib.read_regular(target, target), b"keep")
                if kind == "directory":
                    os.rmdir(path)
                else:
                    os.unlink(path)

    def test_the_minimizer_keeps_what_its_work_directory_holds_but_the_files_of_its_rounds(self):
        self.git_tree()
        status, out, _ = self.command(fuzzlib.main_run, "Model", ["--seeds", "5", "8", "--work", self.work], self.root)
        self.assertEqual(status, 1)
        os.makedirs(os.path.join(self.work, "kept", "deep"))
        for name in ("linux-round-99.json", "input-round-99.json", "linux-round-x.json", os.path.join("kept", "deep", "input-round-1.json")):
            with open(os.path.join(self.work, name), "w") as f:
                f.write("{}")

        def held():
            found = {}
            for directory, _, names in os.walk(self.work):
                for name in names:
                    with open(os.path.join(directory, name), "rb") as f:
                        found[os.path.relpath(os.path.join(directory, name), self.work)] = f.read()
            return found

        before = {name: data for name, data in held().items() if not fuzzlib.ROUND_FILE.match(name)}
        self.assertIn("batch-5-4.json", before)
        self.assertIn(os.path.join("diffs", "s7.json"), before)
        diff = os.path.join(self.work, "diffs", "s7.json")
        status, out, err = self.command(fuzzlib.main_minimize, ["--module", "Model", "--work", self.work, diff], self.root)
        self.assertEqual(status, 0, err)
        self.assertEqual(json.loads(out)["regressions"], ["conformance/regressions/Model/s7.json"])
        after = held()
        self.assertEqual({name: data for name, data in after.items() if not fuzzlib.ROUND_FILE.match(name)}, before)
        self.assertNotIn("linux-round-99.json", after)
        self.assertNotIn("input-round-99.json", after)
        self.assertIn("linux-round-1.json", after)
        # The fuzz run goes on from the records the minimizer left.
        requests = len(self.lines("oracle"))
        status, _, _ = self.command(fuzzlib.main_run, "Model", ["--seeds", "5", "8", "--work", self.work], self.root)
        self.assertEqual((status, len(self.lines("oracle"))), (1, requests))

    def test_the_minimizer_refuses_a_work_directory_that_is_no_directory(self):
        good = self.diff_file("s1", sends(3, 7))
        plain = os.path.join(self.root, "plain")
        with open(plain, "w") as f:
            f.write("kept")
        link = os.path.join(self.root, "link")
        os.symlink(self.work, link)
        with open(os.path.join(self.work, "input-round-1.json"), "w") as f:
            f.write("kept")
        holding = os.path.join(self.root, "holding")
        os.makedirs(os.path.join(holding, "linux-round-7.json"))
        for work in (plain, link, holding):
            with self.subTest(work=work):
                status, out, err = self.command(fuzzlib.main_minimize, ["--module", "Model", "--work", work, good], self.root)
                self.assertEqual((status, out), (2, ""), err)
                self.assertIn("is a directory, where" if work == holding else "is not a directory", err)
        self.assertTrue(os.path.isdir(os.path.join(holding, "linux-round-7.json")))
        with open(plain) as f:
            self.assertEqual(f.read(), "kept")
        self.assertTrue(os.path.isfile(os.path.join(self.work, "input-round-1.json")))
        self.assertEqual(self.lines("conform"), [])

    def test_the_minimizer_refuses_what_is_no_diff_file(self):
        good = self.diff_file("s1", sends(3, 7))
        with open(os.path.join(self.root, "other.json"), "w") as f:
            json.dump({"fuzz": 1, "module": "Other", "case": {"id": "s2", "ops": []}}, f)
        with open(os.path.join(self.root, "long.json"), "w") as f:
            json.dump({"fuzz": 1, "module": "Model", "case": {"id": "s" * 61, "ops": []}}, f)
        for arguments in ([good, good], [os.path.join(self.root, "other.json")], [os.path.join(self.root, "long.json")], [os.path.join(self.root, "missing.json")],
                          [self.root]):
            with self.subTest(arguments=arguments):
                status, out, err = self.command(fuzzlib.main_minimize, ["--module", "Model", "--work", self.work] + arguments, self.root)
                self.assertEqual((status, out), (2, ""), err)
        self.assertFalse(os.path.exists(os.path.join(self.root, "conformance")))
        self.assertEqual(self.lines("conform"), [])


# The stand-in host of the runner's tests, taught the two probes of a fuzzer: the generator
# records for each seed a case of one `send`, and the interpreter the operations of each case,
# after the marker line; an operation `crash`, `trap`, `hang`, or `unknown` does what it says.
FUZZ_HOST = '''
    if behavior in ("fuzz-generate", "fuzz-interpret"):
        with open(os.environ["NASHI_PROBE_INPUT"]) as f:
            given = json.load(f)
        with open(os.path.join(ROOT, "fuzz.inputs"), "a") as f:
            f.write(json.dumps(given) + "\\n")
        records = [{"key": "fuzz", "kind": "value", "value": {"format": 1}}]
        if behavior == "fuzz-generate":
            for seed in range(given["generate"]["start"], given["generate"]["start"] + given["generate"]["count"]):
                name = "s%d" % (seed + 1 if mode == "wrong-seeds" else seed)
                records.append({"key": "case s%d" % seed, "kind": "value", "value": {"id": name, "seed": seed, "ops": [{"op": "send", "value": seed}]}})
        for case in given.get("cases", []):
            sys.stderr.write("NashiFuzz: case %s\\n" % case["id"])
            kinds = [op["op"] for op in case["ops"]]
            if "unknown" in kinds:
                sys.stderr.write("Fatal error: NashiFuzz: unusable input: the operation unknown\\n")
                die(signal.SIGILL)
            if "crash" in kinds:
                sys.stderr.write("boom in the case\\n")
                die(signal.SIGSEGV)
            if "trap" in kinds:
                sys.stderr.write("Fatal error: nashi: unimplemented API reached: Publisher.fake() (declared at Combine/Fake.swift:3)\\n")
                die(signal.SIGILL)
            if "hang" in kinds:
                note("timeout %s 60010 0" % identifier)
                os._exit(70)
            if mode == "drop-case" and case is given["cases"][0]:
                continue
            records.append({"key": "case " + case["id"], "kind": "value", "value": [op.get("value", op["op"]) for op in case["ops"]]})
        RECORDS[behavior] = records
'''
ANCHOR = '    if behavior != "no-document":\n'


def fuzzer_source(name, behave, extra=""):
    return "// SPDX-License-Identifier: Apache-2.0\nimport ProbeKit\n// behave: %s\n%s\nfunc probe_Model_Fuzz_%s(_ r: Recorder) {}\n" % (behave, extra, name)


class LinuxCase(unittest.TestCase):
    def setUp(self):
        self.tree = test_runner.Tree(self)
        assert test_runner.HOST.count(ANCHOR) == 1
        self.tree.write("host.py", test_runner.HOST.replace(ANCHOR, FUZZ_HOST + ANCHOR))
        self.tree.write("fuzz/Model/Interpreter.swift", fuzzer_source("Interpreter", "fuzz-interpret"))
        self.tree.write("fuzz/Model/Generator.swift", fuzzer_source("Generator", "fuzz-generate"))
        self.options = {"gateway": [self.tree.path("gateway")], "registry": [sys.executable, "-B", os.path.join(REPO, "tools", "gen-registry")], "limiter": []}

    def batch(self, *cases):
        return {"fuzz": 1, "module": "Model", "cases": [{"id": name, "ops": ops} for name, ops in cases]}

    def run_batch(self, *cases, **more):
        return fuzzlinux.run(self.tree.root, "Model", batch=self.batch(*cases), **dict(self.options, **more))

    def inputs(self):
        with open(self.tree.path("fuzz.inputs")) as f:
            return [json.loads(line) for line in f]

    def stop(self, status, said, call):
        with self.assertRaises(runner.Stop) as caught:
            call()
        self.assertEqual(caught.exception.status, status, caught.exception.message)
        self.assertIn(said, caught.exception.message)


class LinuxSide(LinuxCase):
    def test_a_batch_is_run_by_the_interpreter_built_as_a_probe_of_the_stage(self):
        result = self.run_batch(("a", sends(1, 2)), ("b", sends(5)))
        with open(self.tree.path("fuzz", "Model", "Interpreter.swift"), "rb") as f:
            digest = runner.sha256(f.read())
        self.assertEqual(result, {"fuzz": 1, "module": "Model", "source_sha256": digest, "batch": self.batch(("a", sends(1, 2)), ("b", sends(5))),
                                  "cases": {"a": ok([1, 2]), "b": ok([5])}})
        staged = self.tree.gateway_calls()[0]
        self.assertIn("probes/probe_Model_Fuzz_Interpreter.swift", staged)
        self.assertIn("probes/probe_Model_Fuzz_Generator.swift", staged)
        self.assertEqual(len(self.tree.gateway_calls()), 1)
        self.assertEqual(self.inputs(), [self.batch(("a", sends(1, 2)), ("b", sends(5)))])
        # The stage is taken away again, and the host was the one the self-check passed.
        self.assertEqual(sorted(os.listdir(self.tree.path("conformance", "ProbeKit", "Linux", "Stage"))), [])
        self.assertGreater(len(self.tree.launches()), 1)

    def test_the_seeds_are_generated_and_then_run_in_the_same_build(self):
        result = fuzzlinux.run(self.tree.root, "Model", seed_range=(40, 3), **self.options)
        cases = [{"id": "s%d" % seed, "seed": seed, "ops": sends(seed)} for seed in (40, 41, 42)]
        self.assertEqual(result["batch"], {"fuzz": 1, "module": "Model", "cases": cases})
        self.assertEqual(result["cases"], {"s%d" % seed: ok([seed]) for seed in (40, 41, 42)})
        self.assertEqual(self.inputs()[0], {"fuzz": 1, "module": "Model", "generate": {"start": 40, "count": 3}})
        self.assertEqual(len(self.tree.gateway_calls()), 1)

    def test_a_case_that_ends_the_host_takes_no_other_case_with_it(self):
        result = self.run_batch(("a", sends(1)), ("b", [{"op": "crash"}]), ("c", sends(3)), ("d", [{"op": "trap"}]), ("e", [{"op": "hang"}]), ("f", sends(6)))
        cases = result["cases"]
        self.assertEqual({name: cases[name] for name in "acf"}, {"a": ok([1]), "c": ok([3]), "f": ok([6])})
        self.assertEqual(cases["b"]["status"], "crash")
        self.assertIn("boom in the case", cases["b"]["detail"])
        self.assertEqual((cases["d"]["status"], cases["d"]["trap"]), ("trap", "Publisher.fake()"))
        self.assertEqual(cases["e"]["status"], "timeout")
        self.assertEqual(set(cases["b"]), {"status", "detail"})
        # Each launch after a case ended the host is given the batch without that case.
        self.assertEqual([[case["id"] for case in given["cases"]] for given in self.inputs()],
                         [list("abcdef"), list("acdef"), list("acef"), list("acf")])

    def test_a_batch_whose_every_case_ends_the_host_still_ends(self):
        result = self.run_batch(("a", [{"op": "crash"}]), ("b", [{"op": "crash"}]))
        self.assertEqual({name: outcome["status"] for name, outcome in result["cases"].items()}, {"a": "crash", "b": "crash"})
        self.assertEqual(self.inputs()[-1]["cases"], [])

    def test_an_input_the_interpreter_refuses_is_a_failure_of_the_run(self):
        self.stop(runner.FAILED, "refused its input", lambda: self.run_batch(("a", sends(1)), ("b", [{"op": "unknown"}])))

    def test_a_document_of_other_cases_than_the_batch_is_a_failure(self):
        self.tree.mode("host", "drop-case")
        self.stop(runner.FAILED, "recorded other cases", lambda: self.run_batch(("a", sends(1)), ("b", sends(2))))

    def test_a_generator_that_gives_other_cases_than_the_seeds_is_a_failure(self):
        self.tree.mode("host", "wrong-seeds")
        self.stop(runner.FAILED, "another id than its seed", lambda: fuzzlinux.run(self.tree.root, "Model", seed_range=(1, 2), **self.options))

    def test_a_fuzzer_that_does_not_compile_or_is_not_there_stops_the_run(self):
        self.tree.write("fuzz/Model/Interpreter.swift", fuzzer_source("Interpreter", "fuzz-interpret", "// DOES_NOT_COMPILE"))
        self.stop(runner.FAILED, "fuzz/Model/Interpreter.swift does not compile", lambda: self.run_batch(("a", sends(1))))
        os.remove(self.tree.path("fuzz", "Model", "Interpreter.swift"))
        self.stop(runner.UNUSABLE, "fuzz/Model/Interpreter.swift", lambda: self.run_batch(("a", sends(1))))
        self.tree.write("fuzz/Model/Interpreter.swift", fuzzer_source("Interpreter", "fuzz-interpret"))
        os.remove(self.tree.path("fuzz", "Model", "Generator.swift"))
        self.assertEqual(self.run_batch(("a", sends(1)))["cases"], {"a": ok([1])})
        self.stop(runner.UNUSABLE, "fuzz/Model/Generator.swift is not there", lambda: fuzzlinux.run(self.tree.root, "Model", seed_range=(1, 2), **self.options))
        os.symlink(self.tree.path("fuzz", "Model", "Interpreter.swift"), self.tree.path("fuzz", "Model", "Generator.swift"))
        self.stop(runner.UNUSABLE, "not a regular file", lambda: self.run_batch(("a", sends(1))))

    def test_a_request_that_is_no_fuzz_run_is_refused_before_anything_is_built(self):
        requests = [
            lambda: fuzzlinux.run(self.tree.root, "Model", **self.options),
            lambda: fuzzlinux.run(self.tree.root, "Model", batch=self.batch(("a", [])), seed_range=(1, 1), **self.options),
            lambda: fuzzlinux.run(self.tree.root, "no/module", batch=self.batch(("a", [])), **self.options),
            lambda: fuzzlinux.run(self.tree.root, "Other", batch=self.batch(("a", [])), **self.options),
            lambda: fuzzlinux.run(self.tree.root, "Model", seed_range=(-1, 1), **self.options),
            lambda: fuzzlinux.run(self.tree.root, "Model", seed_range=(0, 0), **self.options),
            lambda: fuzzlinux.run(self.tree.root, "Model", seed_range=(0, 1001), **self.options),
            lambda: fuzzlinux.run(self.tree.root, "Model", seed_range=(0, True), **self.options),
        ]
        for index, request in enumerate(requests):
            with self.subTest(index=index), self.assertRaises(fuzzlib.Unusable):
                request()
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))

    def test_a_fuzz_run_leaves_what_the_runner_keeps_of_the_probes_of_the_tree(self):
        self.tree.probe("Foundation/Data/count")
        self.tree.probe("Foundation/Data/broken", extra="// DOES_NOT_COMPILE")
        self.tree.run()
        kept = {}
        for name in ("excluded.json", "table.json"):
            with open(self.tree.path(".build", "conform", "conformance", "holdout", name), "rb") as f:
                kept[name] = f.read()
        result = self.tree.result("Foundation/Data/count")
        self.run_batch(("a", sends(1)))
        for name, data in kept.items():
            with open(self.tree.path(".build", "conform", "conformance", "holdout", name), "rb") as f:
                self.assertEqual(f.read(), data, name)
        self.assertEqual(self.tree.result("Foundation/Data/count"), result)
        self.assertEqual(self.tree.result("Foundation/Data/count", public=True), result)
        # No probe of the tree was built or run for the batch.
        self.assertFalse(any("Foundation" in name for name in self.tree.gateway_calls()[-1]))

    def test_a_session_of_the_merge_queue_does_not_keep_a_batch_from_running(self):
        os.environ[runner.SESSION] = "0123456789abcdef"
        self.addCleanup(os.environ.pop, runner.SESSION, None)
        self.assertEqual(self.run_batch(("a", sends(1)))["cases"], {"a": ok([1])})
        self.assertEqual(self.run_batch(("a", sends(1)))["cases"], {"a": ok([1])})
        self.assertEqual(len(self.inputs()), 2)
        self.assertEqual(os.environ[runner.SESSION], "0123456789abcdef")


class Regressions(LinuxCase):
    def regression(self, name, ops, value, **changed):
        document = dict({"regression": 1, "module": "Model", "case": {"id": "s9", "ops": ops}, "expected": {"kind": "value", "value": value}}, **changed)
        return self.tree.write("conformance/regressions/Model/%s.json" % name, json.dumps(document))

    def test_every_case_is_run_and_held_to_what_the_simulator_recorded(self):
        self.regression("s1", sends(1, 2), [1, 2])
        self.regression("s2", sends(4), [4, "more"])
        self.regression("s3", [{"op": "crash"}], ["crash"])
        entries = fuzzlinux.judge_regressions(self.tree.root, **self.options)
        self.assertEqual([(entry["id"], entry["result"]) for entry in entries], [("Model/s1", "PASS"), ("Model/s2", "FAIL"), ("Model/s3", "FAIL")])
        self.assertEqual(entries[0]["details"], [])
        self.assertTrue(entries[1]["details"])
        self.assertIn("ended the host (crash)", entries[2]["details"][0])
        self.assertEqual(len(self.tree.gateway_calls()), 1)

    def test_suffixed_case_is_judged_alongside_original(self):
        self.regression("s1", sends(3, 7), [3, 7, "old regression"])
        self.regression("s1.2", sends(2, 8), [2, 8], case={"id": "s1.2", "ops": sends(2, 8)})
        entries = fuzzlinux.judge_regressions(self.tree.root, **self.options)
        self.assertEqual([(entry["id"], entry["result"]) for entry in entries],
                         [("Model/s1", "FAIL"), ("Model/s1.2", "PASS")])

    def test_a_filter_takes_the_cases_of_its_module_only(self):
        self.regression("s1", sends(1), [1])
        self.assertEqual(fuzzlinux.judge_regressions(self.tree.root, "Other/Area", **self.options), [])
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))
        for prefix in ("Model", "Model/Area", "Model/Area/name"):
            self.assertEqual([entry["result"] for entry in fuzzlinux.judge_regressions(self.tree.root, prefix, **self.options)], ["PASS"])

    def test_a_tree_without_regression_cases_builds_nothing(self):
        self.assertEqual(fuzzlinux.judge_regressions(self.tree.root, **self.options), [])
        os.makedirs(self.tree.path("conformance", "regressions", "Model"))
        self.tree.write("conformance/regressions/.gitkeep", "")
        self.assertEqual(fuzzlinux.judge_regressions(self.tree.root, **self.options), [])
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))

    def test_an_entry_that_is_no_regression_case_is_refused_and_never_passed_over(self):
        def cases():
            yield "another format", lambda: self.regression("s1", [], [], regression=2)
            yield "another module", lambda: self.regression("s1", [], [], module="Other")
            yield "no expected record", lambda: self.regression("s1", [], [], expected=[1])
            yield "no case", lambda: self.regression("s1", [], [], case={"id": "s1"})
            yield "not json", lambda: self.tree.write("conformance/regressions/Model/s1.json", "{")
            yield "another suffix", lambda: self.tree.write("conformance/regressions/Model/s1.JSON", "{}")
            yield "a name that is no case id", lambda: self.tree.write("conformance/regressions/Model/a b.json", "{}")
            yield "a directory", lambda: os.makedirs(self.tree.path("conformance", "regressions", "Model", "s1.json"))
            yield "a link", lambda: os.symlink(self.tree.write("elsewhere.json", json.dumps({"regression": 1, "module": "Model", "case": {"id": "s1", "ops": []},
                                                                                             "expected": {"kind": "value", "value": []}})),
                                               self.tree.path("conformance", "regressions", "Model", "s1.json"))
            yield "a name that differs only in letter case", lambda: self.regression("S5", sends(1), [1])
            yield "a module without a fuzzer", lambda: self.tree.write("conformance/regressions/Other/s1.json", json.dumps(
                {"regression": 1, "module": "Other", "case": {"id": "s1", "ops": []}, "expected": {"kind": "value", "value": []}}))
            yield "a FIFO", lambda: os.mkfifo(self.tree.path("conformance", "regressions", "Model", "s1.json"))
            yield "a file where a module is", lambda: self.tree.write("conformance/regressions/Stray", "x")
            yield "a module that is no name", lambda: self.tree.write("conformance/regressions/no-module/s1.json", "{}")

        for name, make in cases():
            with self.subTest(name=name):
                shutil.rmtree(self.tree.path("conformance", "regressions"), ignore_errors=True)
                os.makedirs(self.tree.path("conformance", "regressions", "Model"))
                self.regression("s5", sends(1), [1])
                make()
                with self.assertRaises(fuzzlib.Unusable):
                    fuzzlinux.judge_regressions(self.tree.root, **self.options)
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))


CHECK = '''
TASKS = [{"seeds": (3, 2)}, {"batch": {"fuzz": 1, "module": "Model", "cases": [{"id": "a", "ops": [{"op": "send", "value": 1}]}]}},
         {"batch": {"fuzz": 1, "module": "Model", "cases": [{"id": "b", "ops": [{"op": "%s"}]}]}, "refused": True}]


def verify(answers):
    (generated, outcomes), (_, fixed), (_, refused) = answers
    problems = []
    if [case["id"] for case in generated["cases"]] != ["s3", "s4"] or sorted(outcomes) != ["s3", "s4"]:
        problems.append("the seeds gave other cases")
    if fixed != {"a": {"status": "ok", "record": {"kind": "value", "value": [%d]}}}:
        problems.append("the fixed case recorded %%r" %% (fixed,))
    if not isinstance(refused, dict) or "refused its input" not in refused.get("refused", ""):
        problems.append("the batch was not refused: %%r" %% (refused,))
    return problems
'''


class SelfCheck(LinuxCase):
    def test_the_tasks_of_a_modules_check_run_in_one_build_and_its_verdict_is_returned(self):
        self.tree.write("fuzz/Model/check.py", CHECK % ("unknown", 1))
        self.assertEqual(fuzzlinux.check(self.tree.root, "Model", **self.options), [])
        self.assertEqual(len(self.tree.gateway_calls()), 1)
        self.tree.write("fuzz/Model/check.py", CHECK % ("unknown", 2))
        self.assertEqual(len(fuzzlinux.check(self.tree.root, "Model", **self.options)), 1)
        # A batch that was to be refused and ran is reported, not passed.
        self.tree.write("fuzz/Model/check.py", CHECK % ("send", 1))
        problems = fuzzlinux.check(self.tree.root, "Model", **self.options)
        self.assertEqual(len(problems), 1)
        self.assertIn("was not refused", problems[0])

    def test_a_check_that_cannot_be_used_is_refused(self):
        with self.assertRaises(fuzzlib.Unusable):
            fuzzlinux.check(self.tree.root, "Model", **self.options)
        for text in ("TASKS = [", "TASKS = [{'seeds': (0, 0)}]\nverify = len", "TASKS = [{'batch': {}}]\nverify = len", "import nothing_there"):
            with self.subTest(text=text):
                self.tree.write("fuzz/Model/check.py", text)
                with self.assertRaises(fuzzlib.Unusable):
                    fuzzlinux.check(self.tree.root, "Model", **self.options)
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))


def load_conform():
    loader = importlib.machinery.SourceFileLoader("nashi_conform_for_fuzz_tests", os.path.join(REPO, "tools", "conform"))
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


class Conform(unittest.TestCase):
    """tools/conform: the --fuzz command line, and what a plain run says of the regression cases."""

    def conform(self, *arguments):
        environment = dict(os.environ, NASHI_CONFORM_SELFTEST="1")
        return subprocess.run([sys.executable, "-B", os.path.join(REPO, "tools", "conform")] + list(arguments), stdin=subprocess.DEVNULL,
                              capture_output=True, text=True, env=environment, timeout=120)

    def test_a_fuzz_command_line_that_cannot_be_used_is_refused(self):
        with tempfile.TemporaryDirectory() as directory:
            bad = os.path.join(directory, "bad.json")
            with open(bad, "w") as f:
                f.write('{"fuzz": 1, "module": "Combine", "cases": [{"id": "a"}]}')
            for arguments in (["--fuzz", "Combine"], ["--fuzz", "Combine", "--seeds", "0", "1", "--input", bad], ["--fuzz", "Combine", "--seeds", "0", "1", "--ratchet"],
                              ["--fuzz", "Combine", "--seeds", "0", "1", "--filter", "Combine"], ["--fuzz", "Combine", "--check", "--seeds", "0", "1"],
                              ["--seeds", "0", "1"], ["--input", bad], ["--check"], ["--output", bad], ["--fuzz", "Combine", "--input", bad],
                              ["--fuzz", "Combine", "--input", directory], ["--fuzz", "Combine", "--seeds", "0", "1001"], ["--fuzz", "Com/bine", "--seeds", "0", "1"],
                              ["--fuzz", "NoSuchModuleOfNashi", "--check"]):
                with self.subTest(arguments=arguments):
                    done = self.conform(*arguments)
                    self.assertEqual(done.returncode, 2, done.stderr)
                    self.assertEqual(done.stdout, "")

    def test_a_test_of_the_judges_builds_no_fuzzer_of_the_tree(self):
        done = self.conform("--fuzz", "Combine", "--seeds", "0", "1")
        self.assertEqual(done.returncode, 3, done.stderr)
        self.assertIn("a test of the judges asked for a build", done.stderr)

    def test_a_plain_run_prints_the_regression_cases_that_fail(self):
        conform = load_conform()
        entries = [{"id": "Combine/s1", "result": "PASS", "details": []}, {"id": "Combine/s2", "result": "FAIL", "details": ["case.value[1]: expected \"a\", got \"b\""]}]
        calls = []

        def judged(root, prefix):
            calls.append((root, prefix))
            return entries

        with unittest.mock.patch.object(conform.fuzzlinux, "judge_regressions", judged):
            self.assertEqual(conform.regressions("/tree", "Combine/Area"), entries)
        self.assertEqual(calls, [("/tree", "Combine/Area")])
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            conform.print_regressions(entries)
            conform.print_regressions([])
        self.assertEqual(out.getvalue(), "FAIL regression Combine/s2\n    case.value[1]: expected \"a\", got \"b\"\n"
                                         "conform: regression cases: 1/2 PASS; not everything passes\n")
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            conform.print_regressions(entries[:1])
        self.assertEqual(out.getvalue(), "conform: regression cases: 1/1 PASS\n")
        for error, status in ((fuzzlib.Unusable("not a regression case"), 2), (runner.Stop(runner.FAILED, "tools/build did not answer"), 3),
                              (runner.Stop(runner.LIMITED, "ended"), 6)):
            def fails(root, prefix, error=error):
                raise error
            with unittest.mock.patch.object(conform.fuzzlinux, "judge_regressions", fails), contextlib.redirect_stderr(io.StringIO()) as err:
                self.assertEqual(conform.regressions("/tree", None), status)
            self.assertIn(error.message if isinstance(error, runner.Stop) else str(error), err.getvalue())

    def plain(self, conform, entries, *arguments):
        """A run of this tree with the probes' run and the judge stood in for."""
        calls = []

        class Session:
            results, left_out = "/results", frozenset()

            def close(self):
                calls.append("close")

        class Report:
            entries, areas, ratchet, overfit, problems, gate, baseline, listed = [], {}, [], [], [], [], False, 0

            def ok(self):
                return True

        def regressed(root, prefix):
            calls.append(("regressions", root, prefix))
            return entries

        out = io.StringIO()
        with unittest.mock.patch.object(conform, "run_probes", lambda *a, **k: (Session(), None)), \
                unittest.mock.patch.object(conform.judge, "run", lambda *a, **k: Report()), \
                unittest.mock.patch.object(conform, "judge_modules", lambda *a, **k: Report()), \
                unittest.mock.patch.object(conform.verify, "run", lambda *a, **k: None), \
                unittest.mock.patch.object(conform, "regressions", regressed), unittest.mock.patch.object(conform, "record_is_tracked", lambda root: True), \
                unittest.mock.patch.object(sys, "argv", ["conform"] + list(arguments)), contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
            status = conform.main()
        return status, out.getvalue(), calls

    def test_a_plain_run_runs_the_regression_cases_after_the_probes_and_fails_with_them(self):
        conform = load_conform()
        passing = [{"id": "Combine/s1", "result": "PASS", "details": []}]
        failing = passing + [{"id": "Combine/s2", "result": "FAIL", "details": ["case.value: differs"]}]
        status, out, calls = self.plain(conform, passing)
        self.assertEqual((status, calls), (0, ["close", ("regressions", REPO, None)]))  # after the probes' run gave up its lock
        self.assertIn("conform: regression cases: 1/1 PASS\n", out)
        status, out, calls = self.plain(conform, failing, "--filter", "Combine/Subjects/")
        self.assertEqual((status, calls), (1, ["close", ("regressions", REPO, "Combine/Subjects")]))
        self.assertIn("FAIL regression Combine/s2\n    case.value: differs\n", out)
        status, out, calls = self.plain(conform, failing, "--json")
        document = json.loads(out)
        self.assertEqual((status, document["ok"], document["regressions"]), (1, False, failing))
        self.assertEqual(self.plain(conform, 3)[0], 3)  # the cases could not be run: no verdict
        # The ratchet, the record, and a run for modules do not run them (the docstring of tools/conform).
        for arguments in (["--record", "--holdout"], ["--modules", "Combine"], ["--ratchet", "--modules", "Combine"]):
            with self.subTest(arguments=arguments):
                status, out, calls = self.plain(conform, failing, *arguments)
                self.assertEqual((status, calls), (0, ["close"]))

    def test_the_ratchet_runs_the_tests_and_the_self_check_of_every_fuzzer_of_the_tree(self):
        conform = load_conform()
        with tempfile.TemporaryDirectory() as root:
            for module, name in (("Beta", "check.py"), ("Alpha", "check.py"), ("Gamma", "Interpreter.swift")):
                os.makedirs(os.path.join(root, "fuzz", module))
                open(os.path.join(root, "fuzz", module, name), "w").close()
            os.makedirs(os.path.join(root, "fuzz", "minimize"))
            calls, answers, tests = [], {}, []

            class Done:
                returncode = 0

            def run(argv, **options):
                tests.append((argv, options["env"].get("NASHI_CONFORM_SELFTEST"), options["env"].get(runner.SESSION)))
                return Done()

            def check(tree, module):
                calls.append((tree, module))
                answer = answers.get(module, [])
                if isinstance(answer, Exception):
                    raise answer
                return answer

            with unittest.mock.patch.object(conform.subprocess, "run", run), unittest.mock.patch.object(conform.fuzzlinux, "check", check), \
                    unittest.mock.patch.dict(os.environ, {runner.SESSION: "0123456789abcdef"}), contextlib.redirect_stderr(io.StringIO()) as err:
                self.assertEqual(conform.fuzzer_checks(root), 0)
                # The tests of this directory, told that they are tests and outside any session; then each fuzzer.
                self.assertEqual(len(tests), 1)
                argv, under_test, session = tests[0]
                self.assertEqual(argv[1:5] + argv[7:], ["-B", "-m", "unittest", "discover", "-p", "test_*.py"])
                self.assertEqual(os.path.abspath(argv[argv.index("-s") + 1]), os.path.dirname(os.path.abspath(__file__)))
                self.assertEqual((under_test, session), ("1", None))
                self.assertEqual(calls, [(root, "Alpha"), (root, "Beta")])
                self.assertEqual(err.getvalue(), "")
                answers["Beta"] = ["the fixed case x gave another log"]
                self.assertEqual(conform.fuzzer_checks(root), 1)
                self.assertIn("the fuzzer of Beta: the fixed case x gave another log", err.getvalue())
                answers["Alpha"] = runner.Stop(runner.FAILED, "tools/build did not answer")
                self.assertEqual(conform.fuzzer_checks(root), 3)
                answers["Alpha"] = fuzzlib.Unusable("check.py cannot be used")
                self.assertEqual(conform.fuzzer_checks(root), 2)
                # Tests that fail: no fuzzer is built, and the ratchet does not pass.
                Done.returncode = 1
                del calls[:]
                self.assertEqual(conform.fuzzer_checks(root), 1)
                self.assertEqual(calls, [])
                self.assertIn("the tests of the differential fuzzers fail", err.getvalue())
        self.assertTrue(os.path.basename(__file__).startswith("test_"))
        self.assertTrue(os.path.isfile(os.path.join(REPO, "fuzz", "Combine", "check.py")))

    def test_the_ratchet_of_this_tree_proves_the_fuzzers_before_it_runs_a_probe(self):
        conform = load_conform()
        calls = []

        class Stopped(Exception):
            pass

        def checks(root):
            calls.append(("fuzzers", root))
            return 1

        def probes(*arguments, **options):
            calls.append(("probes",))
            raise Stopped()

        def ratchet(*arguments, **environment):
            del calls[:]
            with unittest.mock.patch.object(conform, "selftest", lambda: 0), unittest.mock.patch.object(conform, "fuzzer_checks", checks), \
                    unittest.mock.patch.object(conform, "run_probes", probes), unittest.mock.patch.object(sys, "argv", ["conform", "--ratchet"] + list(arguments)), \
                    unittest.mock.patch.dict(os.environ, environment):
                if not environment:
                    os.environ.pop("NASHI_CONFORM_SELFTEST", None)  # patch.dict puts it back
                try:
                    return conform.main()
                except Stopped:
                    return "ran the probes"

        self.assertEqual(ratchet(), 1)
        self.assertEqual(calls, [("fuzzers", REPO)])
        # A change that reaches no judge is given modules, and the fuzzers stand as main's run
        # judged them; a test of the judges builds nothing of the tree.
        self.assertEqual(ratchet("--modules", "Combine"), "ran the probes")
        self.assertEqual(calls, [("probes",)])
        self.assertEqual(ratchet(NASHI_CONFORM_SELFTEST="1"), "ran the probes")
        self.assertEqual(calls, [("probes",)])


class SmallFiles(unittest.TestCase):
    def test_reading_a_small_file_asks_for_no_more_than_the_file(self):
        with tempfile.TemporaryDirectory() as directory:
            path = os.path.join(directory, "small")
            with open(path, "wb") as f:
                f.write(b"0123456789")
            tracemalloc.start()
            try:
                self.assertEqual(fuzzlib.read_regular(path, "it"), b"0123456789")
                self.assertLess(tracemalloc.get_traced_memory()[1], 1024 * 1024)
            finally:
                tracemalloc.stop()

    def test_a_file_that_grew_after_it_was_examined_is_read_whole_up_to_the_limit(self):
        real = os.fstat

        def before(handle):
            return os.stat_result(size if field == stat.ST_SIZE else value for field, value in enumerate(real(handle)[:10]))
        with tempfile.TemporaryDirectory() as directory:
            path = os.path.join(directory, "grown")
            for length, size in ((10, 0), (10, 9), (10, 10), (10, 12), (11, 0), (11, 9), (11, 10), (11, 11)):
                with open(path, "wb") as f:
                    f.write(b"x" * length)
                with self.subTest(length=length, size=size), unittest.mock.patch.object(fuzzlib, "MAX_FILE", 10), \
                        unittest.mock.patch.object(fuzzlib.os, "fstat", before):
                    if length <= 10:
                        self.assertEqual(fuzzlib.read_regular(path, "it"), b"x" * length)
                    else:
                        with self.assertRaisesRegex(fuzzlib.FileTooLarge, "larger than"):
                            fuzzlib.read_regular(path, "it")


if __name__ == "__main__":
    unittest.main()
