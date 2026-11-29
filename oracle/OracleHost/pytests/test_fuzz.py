#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the oracle's part in the differential fuzzers (PROMPT.md §7.7), run by test_run.py:
`oracle/run.sh --input` (oracle/OracleHost/README.md, "Input") against the stand-ins of
test_run.py, and the fuzz batch of the daemon's run job (oracle/README.md, "Fuzz batches")
through the real harness/oracle-request and harness/oracle-daemon of test_daemon.py's repository.
The stand-in host records for each case of its input the number of the case's operations.
"""
import hashlib
import json
import os
import sys
import unittest

import test_daemon
import test_run
from test_run import HELD

PROBE = "Model/Fuzz/Interpreter"
INTERPRETER = b"// SPDX-License-Identifier: Apache-2.0\nimport ProbeKit\nfunc probe_Model_Fuzz_Interpreter(_ r: Recorder) {}\n"


def case(name, operations=1):
    return {"id": name, "ops": [{"op": "send", "value": index} for index in range(operations)]}


def batch(*cases, module="Model"):
    return {"fuzz": 1, "module": module, "cases": list(cases)}


def records(document):
    return {record["key"]: record["value"] for record in json.loads(document)["records"]}


class Input(test_run.OracleRunCase):
    def setUp(self):
        super().setUp()
        self.write("conformance/probes/%s.swift" % PROBE, INTERPRETER)
        self.sources[PROBE] = hashlib.sha256(INTERPRETER).hexdigest()
        self.given = os.path.join(self.tmp, "batch.json")
        self.machine["probes"] = {PROBE: {"cases": {}}}

    def give(self, *cases):
        with open(self.given, "w") as f:
            json.dump(batch(*cases), f)

    def run_input(self, *cases, **options):
        self.give(*cases)
        return self.run_oracle(PROBE, "--input", self.given, **options)

    def inputs(self):
        try:
            with open(os.path.join(self.state, "inputs.jsonl")) as f:
                return [json.loads(line) for line in f]
        except FileNotFoundError:
            return []

    def container(self, *names):
        return os.path.join(self.state, "container", "Documents", "oracle", *names)

    def entry(self):
        self.assertEqual([p["id"] for p in self.report["probes"]], [PROBE])
        return self.report["probes"][0]

    def golden_records(self):
        with open(os.path.join(self.out, self.golden(PROBE))) as f:
            return records(f.read())

    def test_the_probe_reads_the_input_from_the_file_the_variable_names(self):
        self.assertEqual(self.run_input(case("a", 1), case("b", 3)), 0, self.stderr)
        self.assertEqual(self.entry()["status"], "golden")
        self.assertEqual(self.entry()["cases"], {})
        self.assertEqual(self.golden_records(), {"fuzz": {"cases": 2, "format": 1}, "case a": 1, "case b": 3})
        seen = self.inputs()
        self.assertEqual(len(seen), 3)  # three runs, one launch each
        for one in seen:
            self.assertEqual(one, {"path": self.container("input.json"), "ids": ["a", "b"], "module": "Model"})
        self.assertEqual({call["input"] for call in self.launches()}, {self.container("input.json")})
        # The run leaves nothing of the batch in the app's data container.
        self.assertFalse(os.path.lexists(self.container("input.json")))
        self.assertFalse(os.path.lexists(self.container("plan.json")))

    def test_a_run_without_an_input_gives_the_probe_none(self):
        os.environ["SIMCTL_CHILD_NASHI_PROBE_INPUT"] = "/left/by/the/caller"
        self.addCleanup(os.environ.pop, "SIMCTL_CHILD_NASHI_PROBE_INPUT", None)
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertEqual({call["input"] for call in self.launches()}, {None})
        self.assertNotIn("cases", self.report["probes"][0])
        # The probe that reads an input ends the host when it gets none, and that is its outcome.
        self.assertEqual(self.run_oracle(PROBE), 1, self.stderr)
        self.assertEqual(self.entry()["status"], "crash")
        self.assertIn("NASHI_PROBE_INPUT is not set", self.entry()["detail"])
        self.assertNotIn("cases", self.entry())

    def test_a_case_that_ends_the_host_takes_no_other_case_with_it(self):
        self.machine["probes"][PROBE]["cases"] = {"b": {"crash": True}, "d": {"timeout": True}}
        self.assertEqual(self.run_input(case("a", 1), case("b", 2), case("c", 3), case("d", 4), case("e", 5)), 0, self.stderr)
        self.assertEqual(self.entry()["status"], "golden")
        ended = self.entry()["cases"]
        self.assertEqual(set(ended), {"b", "d"})
        self.assertEqual((ended["b"]["status"], ended["d"]["status"]), ("crash", "timeout"))
        self.assertIn("boom in the case b", ended["b"]["detail"])
        self.assertIn("NashiFuzz: case d", ended["d"]["detail"])
        self.assertEqual(self.golden_records(), {"fuzz": {"cases": 3, "format": 1}, "case a": 1, "case c": 3, "case e": 5})
        # The first run finds both; every launch after a case ended the host is without it.
        self.assertEqual([one["ids"] for one in self.inputs()], [list("abcde"), list("acde"), list("ace"), list("ace"), list("ace")])

    def test_a_case_that_first_ends_the_host_in_a_later_run_begins_the_runs_again(self):
        self.machine["probes"][PROBE]["cases"] = {"b": {"crash_on": [2]}}
        self.assertEqual(self.run_input(case("a", 1), case("b", 2), case("c", 3)), 0, self.stderr)
        self.assertEqual(set(self.entry()["cases"]), {"b"})
        self.assertEqual(self.golden_records(), {"fuzz": {"cases": 2, "format": 1}, "case a": 1, "case c": 3})
        self.assertEqual([one["ids"] for one in self.inputs()], [list("abc"), list("abc"), list("ac"), list("ac"), list("ac"), list("ac")])

    def test_runs_that_do_not_record_the_same_give_no_golden(self):
        self.machine["probes"][PROBE]["cases"] = {"b": {"values": [1, 2, 1]}}
        self.assertEqual(self.run_input(case("a"), case("b")), 1, self.stderr)
        self.assertEqual(self.entry()["status"], "quarantined")
        self.assertFalse(os.path.exists(os.path.join(self.out, self.golden(PROBE))))

    def test_a_host_that_ends_outside_every_case_is_the_probes_outcome(self):
        self.machine["probes"][PROBE]["crash_on"] = [1]
        self.assertEqual(self.run_input(case("a"), case("b")), 1, self.stderr)
        self.assertEqual(self.entry()["status"], "crash")
        self.assertNotIn("cases", self.entry())
        self.assertEqual(self.inputs(), [])

    def test_more_cases_that_end_the_host_than_a_run_isolates_stop_it(self):
        names = ["c%03d" % index for index in range(104)]
        self.machine["probes"][PROBE]["cases"] = {name: {"crash": True} for name in names}
        self.assertEqual(self.run_input(*[case(name) for name in names]), 1, self.stderr)
        self.assertEqual(self.entry()["status"], "crash")
        self.assertIn("more cases ended the host than one run isolates", self.entry()["detail"])
        self.assertNotIn("cases", self.entry())
        self.assertEqual(len(self.inputs()), 101)

    def test_cases_that_run_too_long_stop_the_run_sooner(self):
        names = ["c%d" % index for index in range(9)]
        self.machine["probes"][PROBE]["cases"] = {name: {"timeout": True} for name in names}
        self.assertEqual(self.run_input(*[case(name) for name in names]), 1, self.stderr)
        self.assertEqual(self.entry()["status"], "timeout")
        self.assertEqual(len(self.inputs()), 6)

    def test_an_input_that_cannot_be_used_runs_nothing(self):
        other = self.probe("Foundation/Data/count")
        directory = os.path.join(self.tmp, "directory")
        os.makedirs(directory)
        texts = ["{", "[]", json.dumps({"cases": {}}), json.dumps({"cases": [{"ops": []}]}), json.dumps({"cases": [{"id": 3}]}),
                 json.dumps({"cases": [{"id": "a/b"}]}), json.dumps({"cases": [{"id": "a"}, {"id": "a"}]}), '{"cases": [], "cases": []}']
        for text in texts:
            with self.subTest(text=text):
                with open(self.given, "w") as f:
                    f.write(text)
                self.assertEqual(self.run_oracle(PROBE, "--input", self.given), 2, self.stderr)
                self.assertIn("the input", self.report["error"])
                self.assert_nothing_ran()
        for arguments in ([PROBE, "--input", os.path.join(self.tmp, "missing.json")], [PROBE, "--input", directory], [PROBE, "--input"]):
            with self.subTest(arguments=arguments):
                self.assertEqual(self.run_oracle(*arguments), 2, self.stderr)
                self.assert_nothing_ran()
        self.give(case("a"))
        self.assertEqual(self.run_oracle(PROBE, other, "--input", self.given), 2, self.stderr)
        self.assertIn("--input is read by one probe", self.report["error"])
        self.assert_nothing_ran()

    def test_an_entry_in_the_way_of_the_input_stops_the_run(self):
        for make in (lambda path: os.makedirs(path), lambda path: os.symlink(os.path.join(self.tmp, "elsewhere"), path)):
            with self.subTest():
                self.reset()
                os.makedirs(self.container())
                make(self.container("input.json"))
                self.assertEqual(self.run_input(case("a")), 4, self.stderr)
                self.assertIn("input.json is in the way", self.report["error"])
                self.assertFalse(os.path.exists(os.path.join(self.tmp, "elsewhere")))
                self.assertTrue(os.path.lexists(self.container("input.json")))

    def test_an_input_left_by_an_earlier_run_is_not_read_by_a_run_without_one(self):
        self.assertEqual(self.run_input(case("a")), 0, self.stderr)
        os.makedirs(self.container(), exist_ok=True)
        with open(self.container("input.json"), "w") as f:
            json.dump(batch(case("stale")), f)
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.run_oracle(a), 0, self.stderr)
        self.assertFalse(os.path.lexists(self.container("input.json")))


class Batches(test_daemon.DaemonCase):
    def setUp(self):
        super().setUp()
        self.write("fuzz/Model/Interpreter.swift", INTERPRETER)
        self.machine["probes"] = {PROBE: {"cases": {}}}
        self.environment_digest = test_daemon.digest(self.read(os.path.join(self.root, "oracle", "ORACLE_ENV.json")))

    def give(self, name, *cases, **options):
        relative = "fuzz/Model/batches/%s.json" % name
        self.write(relative, json.dumps(batch(*cases, **options)).encode())
        return relative

    def fuzz(self):
        self.assertEqual(self.result["probes"], [])
        return self.result["fuzz"]

    def untouched(self):
        """Nothing of a fuzz batch is written into the worktree that asked."""
        self.assertFalse(os.path.exists(os.path.join(self.root, "conformance", "goldens")))
        self.assertFalse(os.path.exists(os.path.join(self.root, "conformance", "quarantine.txt")))

    def test_a_batch_runs_through_the_interpreter_and_its_document_is_in_the_result(self):
        self.probe("Foundation/Data/count")
        self.probe("Foundation/Data/kept", held=True)
        relative = self.give("b1", case("a", 2), case("b", 5))
        self.assertEqual(self.ask(relative), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.result["ok"], self.result["exit"], self.result["error"], self.result["kind"]), (True, 0, None, "run"))
        self.assertEqual(self.result["oracle_env_sha256"], self.environment_digest)
        fuzz = self.fuzz()
        self.assertEqual({key: fuzz[key] for key in ("batch", "module", "status", "detail", "cached", "cases")},
                         {"batch": relative, "module": "Model", "status": "golden", "detail": "", "cached": False, "cases": {}})
        self.assertEqual(fuzz["input_sha256"], test_daemon.digest(self.read(os.path.join(self.root, relative))))
        self.assertEqual(fuzz["source_sha256"], test_daemon.digest(INTERPRETER))
        self.assertEqual(records(fuzz["document"]), {"fuzz": {"cases": 2, "format": 1}, "case a": 2, "case b": 5})
        self.assertEqual(json.loads(fuzz["document"])["probe"], PROBE)
        self.untouched()
        # The Mac got the interpreter as the one probe of the tree, and no probe of either set.
        tree = os.path.join(self.mac, "tree", "conformance")
        self.assertEqual(self.files(os.path.join(tree, "probes"), ".swift"), [os.path.join(tree, "probes", PROBE + ".swift")])
        self.assertEqual(self.read(os.path.join(tree, "probes", PROBE + ".swift")), INTERPRETER)
        self.assertEqual(os.listdir(os.path.join(tree, HELD)), [])
        self.assertFalse(os.path.exists(os.path.join(self.mac, "out")))

    def test_the_same_batch_is_never_run_twice(self):
        relative = self.give("b1", case("a"))
        self.assertEqual(self.ask(relative), 0, self.stderr + self.daemon_log())
        first = self.fuzz()
        self.assertEqual(self.ask(relative), 0, self.stderr + self.daemon_log())
        self.assertEqual(self.fuzz(), dict(first, cached=True))
        self.assertEqual(self.sent(), 1)
        # The same cases under another name are the same batch; other cases, or another
        # interpreter, are not.
        self.assertEqual(self.ask(self.give("b2", case("a"))), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.fuzz()["cached"], self.sent()), (True, 1))
        self.assertEqual(self.ask(self.give("b3", case("a", 2))), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.fuzz()["cached"], self.sent()), (False, 2))
        self.write("fuzz/Model/Interpreter.swift", INTERPRETER + b"// changed\n")
        self.assertEqual(self.ask(relative), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.fuzz()["cached"], self.sent()), (False, 3))
        self.assertEqual(self.fuzz()["source_sha256"], test_daemon.digest(INTERPRETER + b"// changed\n"))

    def test_the_cases_that_ended_the_host_are_named_and_the_rest_recorded(self):
        self.machine["probes"][PROBE]["cases"] = {"b": {"crash": True}}
        relative = self.give("b1", case("a"), case("b"), case("c", 3))
        self.assertEqual(self.ask(relative), 0, self.stderr + self.daemon_log())
        fuzz = self.fuzz()
        self.assertEqual(set(fuzz["cases"]), {"b"})
        self.assertEqual(fuzz["cases"]["b"]["status"], "crash")
        self.assertEqual(records(fuzz["document"]), {"fuzz": {"cases": 2, "format": 1}, "case a": 1, "case c": 3})
        self.assertEqual(self.ask(relative), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.fuzz()["cached"], set(self.fuzz()["cases"])), (True, {"b"}))

    def test_a_batch_without_a_document_has_status_1_and_writes_no_quarantine_line(self):
        self.machine["probes"][PROBE]["cases"] = {"a": {"values": [1, 2, 3]}}
        relative = self.give("b1", case("a"))
        self.assertEqual(self.ask(relative), 1, self.stderr + self.daemon_log())
        self.assertEqual((self.fuzz()["status"], self.fuzz()["document"], self.result["ok"]), ("quarantined", None, False))
        self.untouched()
        self.machine["build_errors"] = {PROBE: "cannot find 'x' in scope"}
        self.assertEqual(self.ask(self.give("b2", case("b"))), 1, self.stderr + self.daemon_log())
        self.assertEqual(self.fuzz()["status"], "build_error")
        self.assertIn("cannot find 'x' in scope", self.fuzz()["detail"])

    def test_a_request_that_is_no_batch_is_refused_and_nothing_is_sent(self):
        good = self.give("b1", case("a"))
        a = self.probe("Foundation/Data/count")
        self.write("fuzz/Model/batches/other.json", json.dumps(batch(case("a"), module="Other")).encode())
        self.write("fuzz/Model/batches/twice.json", json.dumps(batch(case("a"), case("a"))).encode())
        self.write("fuzz/Model/batches/noops.json", json.dumps(batch({"id": "a"})).encode())
        self.write("fuzz/Model/batches/format.json", json.dumps(dict(batch(case("a")), fuzz=True)).encode())
        self.write("fuzz/Model/batches/broken.json", b"{")
        self.write("fuzz/Other/batches/b1.json", json.dumps(batch(case("a"), module="Other")).encode())
        os.symlink(os.path.join(self.root, good), os.path.join(self.root, "fuzz", "Model", "batches", "link.json"))
        requests = [[good, a], [a, good], [good, self.give("b2", case("b"))], ["fuzz/Model/batches/missing.json"], ["fuzz/Model/batches/other.json"],
                    ["fuzz/Model/batches/twice.json"], ["fuzz/Model/batches/noops.json"], ["fuzz/Model/batches/format.json"],
                    ["fuzz/Model/batches/broken.json"], ["fuzz/Model/batches/link.json"], ["fuzz/Other/batches/b1.json"], ["fuzz/Model/Interpreter.swift"],
                    ["fuzz/Model/batches/../batches/b1.json"], ["fuzz/Model/batches/b 1.json"]]
        for request in requests:
            with self.subTest(request=request):
                self.assertEqual(self.ask(*request), 2, self.stderr + self.daemon_log())
                self.assertNotIn("fuzz", self.result)
                self.assertIsInstance(self.result["error"], str)
        self.assertEqual(self.sent(), 0)
        self.untouched()

    def test_a_cache_entry_that_is_not_the_batchs_fails_it_and_removing_it_runs_it_again(self):
        relative = self.give("b1", case("a"))
        self.assertEqual(self.ask(relative), 0, self.stderr + self.daemon_log())
        entries = self.files(os.path.join(self.main, "oracle", "cache", "fuzz"), ".json")
        self.assertEqual(len(entries), 1)
        with open(entries[0]) as f:
            entry = json.load(f)
        self.assertEqual(entry["status"], "golden")
        with open(entries[0], "w") as f:
            json.dump(dict(entry, document=entry["document"].replace('"case a"', '"case z"')), f)
        self.assertEqual(self.ask(relative), 4, self.stderr + self.daemon_log())
        self.assertEqual(self.fuzz()["status"], "error")
        self.assertIn("remove oracle/cache/fuzz/", self.fuzz()["detail"])
        self.assertIsNone(self.fuzz()["document"])
        os.remove(entries[0])
        self.assertEqual(self.ask(relative), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.fuzz()["cached"], self.sent()), (False, 2))

    def test_a_run_that_reports_other_cases_than_the_batch_is_an_error(self):
        relative = self.give("b1", case("a"), case("b"))
        golden = os.path.join("conformance", "goldens", PROBE + ".json")
        document = json.dumps({"probe": PROBE, "schema": 1, "source_sha256": test_daemon.digest(INTERPRETER), "screenshots": [],
                               "records": [{"key": "fuzz", "kind": "value", "value": {}}, {"key": "case a", "kind": "value", "value": 1}]}) + "\n"
        entry = {"id": PROBE, "holdout": False, "source_sha256": test_daemon.digest(INTERPRETER), "status": "golden", "detail": "", "screenshots": [],
                 "golden": golden, "cases": {}}
        script = "mkdir -p out/%s work/shots && cat > out/%s <<'NASHI_DOC'\n%sNASHI_DOC" % (os.path.dirname(golden), golden, document)
        self.fake_run({"probes": [entry], "oracle_env_sha256": self.environment_digest}, 0, script)
        self.assertEqual(self.ask(relative), 4, self.stderr + self.daemon_log())
        self.assertEqual(self.fuzz()["status"], "error")
        self.assertIn("one record for each case", self.fuzz()["detail"])
        self.assertEqual(self.files(os.path.join(self.main, "oracle", "cache"), ".json"), [])
        # A case named as having ended the host that the batch does not hold is one too.
        self.fake_run({"probes": [dict(entry, cases={"z": {"status": "crash", "detail": ""}})], "oracle_env_sha256": self.environment_digest}, 0, script)
        self.assertEqual(self.ask(relative), 4, self.stderr + self.daemon_log())
        self.assertIn("not cases of the batch", self.fuzz()["detail"])


class Contract(unittest.TestCase):
    def test_make_check_runs_these_tests(self):
        # test_run.py, the file `make lint` names, runs the module test_daemon by name, and
        # loading that module by name gives these tests with its own.
        loaded = unittest.defaultTestLoader.loadTestsFromName("test_daemon")

        def names(suite):
            for test in suite:
                if isinstance(test, unittest.TestSuite):
                    yield from names(test)
                else:
                    yield test.id()

        found = set(names(loaded))
        mine = set(names(unittest.defaultTestLoader.loadTestsFromModule(__import__(__name__))))
        self.assertTrue(mine and mine <= found, sorted(mine - found)[:3])
        self.assertIn("test_daemon.Goldens.test_goldens_of_both_sets_are_written_into_the_worktree_that_asked", found)

    def test_a_case_id_is_the_same_thing_to_every_part(self):
        # fuzz/minimize/README.md, "Batch": 1 to 80 letters, digits, `_`, `.`, and `-`, not starting with `.` or `-`.
        sys.path.insert(0, os.path.join(test_run.REPO, "fuzz", "minimize"))
        try:
            import fuzzlib
        finally:
            sys.path.pop(0)
        run = test_run.load_source("nashi_oracle_run_for_fuzz", os.path.join(test_run.REPO, "oracle", "OracleHost", "run.py"))
        daemon = test_run.load_source("nashi_oracle_daemon_for_fuzz", os.path.join(test_run.REPO, "harness", "oracle-daemon"))
        good = ["s0", "s17.r3.12", "a_b-c.d", "_x", "9", "x" * 80]
        bad = ["", ".x", "-x", "a b", "a/b", "x" * 81, "s1\n", "é"]
        for pattern in (fuzzlib.CASE_ID, run.CASE_ID, daemon.FUZZ_CASE):
            self.assertEqual([name for name in good if not pattern.match(name)], [])
            self.assertEqual([name for name in bad if pattern.match(name)], [])
        self.assertEqual((fuzzlib.MARKER, fuzzlib.INPUT_VARIABLE), (run.CASE_MARKER, run.INPUT_VARIABLE))

    def test_a_probe_of_a_module_named_fuzz_is_not_taken_for_a_batch(self):
        daemon = test_run.load_source("nashi_oracle_daemon_for_fuzz", os.path.join(test_run.REPO, "harness", "oracle-daemon"))
        self.assertFalse(daemon.is_fuzz({"probes": ["fuzz/Area/name", "Combine/Fuzz/Interpreter"]}))
        self.assertTrue(daemon.is_fuzz({"probes": ["fuzz/Combine/batches/b1.json"]}))
        self.assertTrue(daemon.is_fuzz({"probes": ["Foundation/Data/count", "fuzz/x.json"]}))
        self.assertFalse(daemon.is_fuzz({"probes": None}))

    def test_the_version_of_the_fuzz_batch_is_that_of_the_readme(self):
        with open(os.path.join(test_run.REPO, "oracle", "README.md")) as f:
            self.assertIn("| Fuzz batch | \"Fuzz batches\" | `fuzz-batch` 1 |", f.read())
        with open(os.path.join(test_run.REPO, "harness", "oracle-daemon")) as f:
            self.assertRegex(f.read(), r"(?m)^FUZZ_VERSION = 1$")


if __name__ == "__main__":
    unittest.main()
