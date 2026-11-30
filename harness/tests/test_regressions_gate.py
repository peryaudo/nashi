#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests that no change merges past a regression case of the differential fuzzers that fails
(PROMPT.md §7.7, §2.3 item 4). Run by `make check` through test_merge_request.py.

ComparatorTest runs `main` of the real tools/conform with the probes' run and the judge of the
probes stood in for, and the regression cases real: they lie in the stand-in tree of the fuzzers'
own tests (fuzz/minimize/tests/test_fuzz.py), whose build gateway and host are stand-ins, and are
run and compared by the real fuzzlinux.judge_regressions. QueueTest runs the real
harness/merge-request in a throwaway repository whose `make check` and tools/conform write down
how they were asked; RealQueueTest gives it the real tools/check-scope as main's tool.
"""
import contextlib
import io
import json
import os
import shutil
import subprocess
import sys
import unittest
import unittest.mock

HERE = os.path.dirname(os.path.abspath(__file__))
REPOSITORY = os.path.dirname(os.path.dirname(HERE))
CONFORM = os.path.join(REPOSITORY, "tools", "conform")
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(REPOSITORY, "fuzz", "minimize", "tests"))
import test_fuzz as fuzzers  # noqa: E402
import test_merge_scope as scoped  # noqa: E402

AREA = "Model/Area"
FAILS = "FAIL regression Model/s2\n"
ONE_FAILS = "1 of the 2 regression cases of conformance/regressions fails: Model/s2"


class Session:
    results, left_out = "/results", frozenset()

    def __init__(self, calls):
        self.calls = calls

    def close(self):
        self.calls.append("close")


class Verification:
    def ok(self):
        return True

    def lines(self):
        return ["conform: the judges are verified (a stand-in)"]

    def as_json(self):
        return {"ok": True}


class ComparatorTest(fuzzers.LinuxCase):
    def setUp(self):
        super().setUp()
        self.conform = fuzzers.load_conform()
        self.fault = None        # what the run of the cases raises in place of running
        self.violations = []     # what the stand-in judge of the probes found
        self.under_test = False  # whether the run is told that it is a test of the judges

    def case(self, name, ops, value, module="Model"):
        document = {"regression": 1, "module": module, "case": {"id": name, "ops": ops}, "expected": {"kind": "value", "value": value}}
        return self.tree.write("conformance/regressions/%s/%s.json" % (module, name), json.dumps(document))

    def passing(self):
        self.case("s1", fuzzers.sends(1, 2), [1, 2])

    def failing(self):
        self.passing()
        self.case("s2", fuzzers.sends(4), [4, "more"])

    def run_conform(self, *arguments):
        """(exit code, standard output, standard error, what was called in order) of main."""
        conform, calls = self.conform, []
        real = conform.fuzzlinux.judge_regressions

        def cases(root, prefix):
            # The tree the command line names is the repository; its cases are the stand-in tree's.
            calls.append(("regressions", root, prefix))
            if self.fault is not None:
                raise self.fault
            return real(self.tree.root, prefix, **self.options)

        modules = conform.fuzzlinux.regression_modules

        def judged(*positional, **named):
            calls.append(("judge", named["mode"]))
            report = conform.judge.Report()
            report.ratchet = list(self.violations)
            return report

        def probes(*positional, **named):
            calls.append("probes")
            return Session(calls), None

        out, err = io.StringIO(), io.StringIO()
        with unittest.mock.patch.object(conform, "run_probes", probes), unittest.mock.patch.object(conform.judge, "run", judged), \
                unittest.mock.patch.object(conform.judge, "check_baseline", lambda root, area: None), \
                unittest.mock.patch.object(conform.verify, "run", lambda *a, **k: Verification()), \
                unittest.mock.patch.object(conform, "selftest", lambda: 0), unittest.mock.patch.object(conform, "fuzzer_checks", lambda root: 0), \
                unittest.mock.patch.object(conform, "record_is_tracked", lambda root: True), \
                unittest.mock.patch.object(conform.fuzzlinux, "judge_regressions", cases), \
                unittest.mock.patch.object(conform.fuzzlinux, "regression_modules", lambda root: modules(self.tree.root)), \
                unittest.mock.patch.dict(os.environ), \
                unittest.mock.patch.object(sys, "argv", ["conform"] + list(arguments)), contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            if self.under_test:
                os.environ[conform.runner.SELFTEST] = "1"
            else:
                os.environ.pop(conform.runner.SELFTEST, None)
            try:
                status = conform.main()
            except SystemExit as stopped:
                status = stopped.code
        return status, out.getvalue(), err.getvalue(), calls

    def ran(self, calls):
        return [call[2] for call in calls if call[0] == "regressions"]

    # ---- the ratchet ----

    def test_the_ratchet_runs_the_cases_of_every_module_after_the_probes(self):
        self.passing()
        status, out, _, calls = self.run_conform("--ratchet")
        self.assertEqual(status, 0, out)
        self.assertEqual(calls, ["probes", ("judge", "ratchet"), "close", ("regressions", REPOSITORY, None)])
        self.assertIn("conform: ratchet ok (0 probes listed)\n", out)
        self.assertIn("conform: regression cases: 1/1 PASS\n", out)
        self.assertEqual(len(self.tree.gateway_calls()), 1)  # the case was built and run, by the stand-in gateway

    def test_a_case_that_fails_violates_the_ratchet(self):
        self.failing()
        status, out, _, calls = self.run_conform("--ratchet")
        self.assertEqual(status, 1, out)
        self.assertEqual(self.ran(calls), [None])
        self.assertIn("conform: %s\n" % ONE_FAILS, out)
        self.assertIn("conform: ratchet violated (0 probes listed)\n", out)
        self.assertNotIn("ratchet ok", out)
        self.assertIn(FAILS, out)
        self.assertIn("conform: regression cases: 1/2 PASS; not everything passes\n", out)
        status, out, _, _ = self.run_conform("--ratchet", "--json")
        document = json.loads(out)
        self.assertEqual((status, document["ok"], document["problems"]), (1, False, [ONE_FAILS]))
        self.assertEqual([(entry["id"], entry["result"]) for entry in document["regressions"]], [("Model/s1", "PASS"), ("Model/s2", "FAIL")])

    def test_the_ratchet_for_modules_runs_no_case_and_says_who_does(self):
        # fuzz/minimize/tests holds the comparator to this; harness/merge-request runs the cases then (QueueTest).
        self.failing()
        status, out, _, calls = self.run_conform("--ratchet", "--modules", "Model")
        self.assertEqual((status, self.ran(calls)), (0, []))
        self.assertIn("--ratchet --modules runs no regression\n      case: harness/merge-request", self.conform.__doc__)

    # ---- the gate ----

    def test_the_gate_runs_the_cases_of_every_module_and_a_case_that_fails_closes_it(self):
        for flags in (["--gate", "--holdout", "--filter", AREA], ["--gate", "--holdout", "--baseline", "--filter", AREA]):
            with self.subTest(flags=flags):
                shutil.rmtree(self.tree.path("conformance", "regressions"), ignore_errors=True)
                self.passing()
                status, out, _, calls = self.run_conform(*flags)
                self.assertEqual(status, 0, out)
                self.assertEqual(calls, ["probes", ("judge", "gate"), "close", ("regressions", REPOSITORY, None)])
                self.assertIn("gate open\n", out)
                self.failing()
                status, out, _, calls = self.run_conform(*flags)
                self.assertEqual((status, self.ran(calls)), (1, [None]), out)
                self.assertIn("GATE %s\n" % ONE_FAILS, out)
                self.assertIn("gate closed\n", out)
                self.assertNotIn("gate open", out)
                self.assertIn(FAILS, out)
                status, out, _, _ = self.run_conform(*(flags + ["--json"]))
                document = json.loads(out)
                self.assertEqual((status, document["ok"], document["gate"]), (1, False, [ONE_FAILS]))

    def test_the_gate_for_modules_runs_the_cases_of_those_modules(self):
        self.failing()
        status, out, _, calls = self.run_conform("--gate", "--holdout", "--filter", AREA, "--modules", "Zeta,Model,Alpha")
        self.assertEqual((status, self.ran(calls)), (1, ["Alpha", "Model", "Zeta"]), out)
        self.assertIn("GATE %s\n" % ONE_FAILS, out)
        # The cases of a module that is not named stand as main judged them.
        status, out, _, calls = self.run_conform("--gate", "--holdout", "--filter", "Other/Area", "--modules", "Other")
        self.assertEqual((status, self.ran(calls)), (0, ["Other"]), out)
        self.assertIn("gate open\n", out)

    # ---- cases that could not be run ----

    def test_cases_that_could_not_be_run_are_no_verdict(self):
        self.passing()
        runner = self.conform.runner
        for flags in (["--ratchet"], ["--gate", "--holdout", "--filter", AREA], ["--gate", "--holdout", "--filter", AREA, "--modules", "Model"]):
            for fault, expected in ((runner.Stop(runner.FAILED, "the build daemon did not answer"), runner.FAILED),
                                    (runner.Stop(runner.LIMITED, "the build was ended"), runner.LIMITED),
                                    (fuzzers.fuzzlib.Unusable("x is not a regression case"), 2)):
                with self.subTest(flags=flags, expected=expected):
                    self.fault, self.violations = fault, []
                    status, out, err, _ = self.run_conform(*flags)
                    self.assertEqual(status, expected, out + err)
                    self.assertIn(fault.message if isinstance(fault, runner.Stop) else str(fault), err)
                    self.assertEqual(out, "")  # no verdict is printed of a run that reached none
                    # What the probes had already failed stays failed, and is shown.
                    self.violations = [{"id": "Model/Area/name", "set": self.conform.judge.PUBLIC, "result": "FAIL", "details": ["differs"]}]
                    status, out, err, _ = self.run_conform(*flags)
                    self.assertEqual(status, 1, out + err)
                    self.assertIn("RATCHET Model/Area/name is listed in PASSING.txt and is now FAIL\n", out)
                    self.assertIn(fault.message if isinstance(fault, runner.Stop) else str(fault), err)
        self.fault, self.violations = None, []

    # ---- an interpreter the tree keeps from compiling ----

    def broken(self, module="Model"):
        source = fuzzers.fuzzer_source("Interpreter", "fuzz-interpret", "// DOES_NOT_COMPILE").replace("probe_Model_", "probe_%s_" % module)
        self.tree.write("fuzz/%s/Interpreter.swift" % module, source)

    def test_an_interpreter_that_does_not_compile_fails_every_case_of_its_module(self):
        # Built by the real FuzzRunner through the stand-in gateway, which leaves the source out.
        self.failing()
        self.broken()
        said = "fuzz/Model/Interpreter.swift does not compile:"
        both = [("Model/s1", "FAIL"), ("Model/s2", "FAIL")]
        for flags, asked in ((["--regressions"], [None, "Model"]), (["--regressions", "--modules", "Model,Other"], ["Model", "Other"])):
            with self.subTest(flags=flags):
                status, out, err, calls = self.run_conform(*flags)
                self.assertEqual((status, self.ran(calls)), (1, asked), out + err)
                self.assertIn("FAIL regression Model/s1\n    %s\n" % said, out)
                self.assertIn("FAIL regression Model/s2\n    %s\n" % said, out)
                self.assertIn("conform: regression cases: 0/2 PASS; not everything passes\n", out)
                self.assertNotIn("could not be run", err)
                status, out, _, _ = self.run_conform(*(flags + ["--json"]))
                document = json.loads(out)
                self.assertEqual((status, document["ok"], [(entry["id"], entry["result"]) for entry in document["regressions"]]), (1, False, both))
                self.assertEqual({entry["details"][0] for entry in document["regressions"]}, {said})
        two = "2 of the 2 regression cases of conformance/regressions fail: Model/s1, Model/s2"
        status, out, err, _ = self.run_conform("--ratchet")
        self.assertEqual(status, 1, out + err)
        self.assertIn("conform: %s\n" % two, out)
        self.assertIn("conform: ratchet violated (0 probes listed)\n", out)
        for flags in (["--gate", "--holdout", "--filter", AREA], ["--gate", "--holdout", "--filter", AREA, "--modules", "Model"]):
            with self.subTest(flags=flags):
                status, out, err, _ = self.run_conform(*flags)
                self.assertEqual(status, 1, out + err)
                self.assertIn("GATE %s\n" % two, out)
                self.assertIn("gate closed\n", out)
                self.assertNotIn("gate open", out)

    def test_the_cases_of_the_other_modules_are_still_judged(self):
        self.failing()
        self.case("t1", fuzzers.sends(1), [1], module="Broken")
        self.broken("Broken")
        for flags in (["--regressions"], ["--regressions", "--modules", "Model,Broken"]):
            with self.subTest(flags=flags):
                status, out, err, _ = self.run_conform(*(flags + ["--json"]))
                self.assertEqual(status, 1, out + err)
                self.assertEqual([(entry["id"], entry["result"]) for entry in json.loads(out)["regressions"]],
                                 [("Broken/t1", "FAIL"), ("Model/s1", "PASS"), ("Model/s2", "FAIL")])

    def test_only_a_fuzzer_that_does_not_compile_is_a_verdict_of_a_run_that_stopped(self):
        self.passing()
        runner = self.conform.runner
        for fault, flags, expected in (
                (runner.Stop(runner.LIMITED, "fuzz/Model/Interpreter.swift does not compile:\nended"), ["--regressions"], runner.LIMITED),
                (runner.Stop(runner.FAILED, "the build said: fuzz/Model/Interpreter.swift does not compile:\nx"), ["--regressions"], runner.FAILED),
                (runner.Stop(runner.FAILED, "fuzz/Model/Interpreter.swift does not compile"), ["--regressions"], runner.FAILED),
                (runner.Stop(runner.FAILED, "fuzz/Other/Interpreter.swift does not compile:\nx"), ["--regressions", "--modules", "Model"], runner.FAILED)):
            with self.subTest(fault=fault.message, status=fault.status):
                self.fault = fault
                status, out, err, _ = self.run_conform(*flags)
                self.assertEqual((status, out), (expected, ""), err)
                self.assertIn("the regression cases could not be run: " + fault.message, err)
        self.fault = None

    def test_an_entry_that_is_no_case_is_refused_by_the_ratchet_and_the_gate(self):
        self.passing()
        self.tree.write("conformance/regressions/Model/notes.txt", "not a case\n")
        for flags in (["--ratchet"], ["--gate", "--holdout", "--filter", AREA], ["--gate", "--holdout", "--filter", "Other/Area", "--modules", "Other"],
                      ["--regressions"], ["--regressions", "--modules", "Other"]):
            with self.subTest(flags=flags):
                status, out, err, _ = self.run_conform(*flags)
                self.assertEqual(status, 2, out + err)
                self.assertIn("conformance/regressions/Model/notes.txt is not a regression case", err)

    def test_results_from_somewhere_else_and_the_record_run_no_case(self):
        self.failing()
        for flags in (["--ratchet", "--root", self.tree.root], ["--gate", "--holdout", "--filter", AREA, "--root", self.tree.root],
                      ["--gate", "--holdout", "--filter", AREA, "--results", self.tree.root], ["--record", "--holdout"]):
            with self.subTest(flags=flags):
                status, out, err, calls = self.run_conform(*flags)
                self.assertEqual((status, self.ran(calls)), (0, []), out + err)

    def test_a_test_of_the_judges_which_builds_nothing_of_the_tree_gets_no_case_run(self):
        # The runner refuses to build the repository for such a run, so its probes' run is a
        # stand-in (tools/comparator/test_conform.py) and no real ratchet or gate is ever one.
        self.failing()
        self.under_test = True
        for flags in (["--ratchet"], ["--gate", "--holdout", "--filter", AREA]):
            with self.subTest(flags=flags):
                status, out, err, calls = self.run_conform(*flags)
                self.assertEqual((status, self.ran(calls)), (0, []), out + err)
        self.assertEqual(self.conform.run_probes.__name__, "run_probes")
        with self.assertRaises(self.conform.runner.Stop) as refused, unittest.mock.patch.dict(os.environ, {self.conform.runner.SELFTEST: "1"}):
            self.conform.runner.Runner(REPOSITORY).run()
        self.assertIn("a test of the judges asked for a build", refused.exception.message)

    # ---- the cases alone ----

    def test_the_cases_alone_are_run_without_any_probe(self):
        self.passing()
        status, out, err, calls = self.run_conform("--regressions")
        self.assertEqual((status, out, calls), (0, "conform: regression cases: 1/1 PASS\n", [("regressions", REPOSITORY, None)]), err)
        self.failing()
        status, out, _, calls = self.run_conform("--regressions")
        self.assertEqual((status, calls), (1, [("regressions", REPOSITORY, None)]))
        self.assertTrue(out.startswith(FAILS), out)
        self.assertTrue(out.endswith("conform: regression cases: 1/2 PASS; not everything passes\n"), out)
        status, out, _, calls = self.run_conform("--regressions", "--modules", "Zeta,Model")
        self.assertEqual((status, self.ran(calls)), (1, ["Model", "Zeta"]))
        status, out, _, _ = self.run_conform("--regressions", "--modules", "Model", "--json")
        document = json.loads(out)
        self.assertEqual((status, document["ok"], document["mode"], document["modules"]), (1, False, "regressions", ["Model"]))
        self.assertEqual([(entry["id"], entry["result"]) for entry in document["regressions"]], [("Model/s1", "PASS"), ("Model/s2", "FAIL")])

    def test_no_case_to_run_passes_and_says_so(self):
        status, out, _, calls = self.run_conform("--regressions")
        self.assertEqual((status, out), (0, "conform: regression cases: none\n"))
        self.failing()
        status, out, _, calls = self.run_conform("--regressions", "--modules", "Other,Absent")
        self.assertEqual((status, out, self.ran(calls)), (0, "conform: regression cases: none of Absent, Other\n", ["Absent", "Other"]))
        status, out, _, _ = self.run_conform("--regressions", "--modules", "Other", "--json")
        self.assertEqual((status, json.loads(out)), (0, {"ok": True, "mode": "regressions", "modules": ["Other"], "regressions": []}))

    def test_cases_alone_that_could_not_be_run_are_no_verdict(self):
        self.passing()
        runner = self.conform.runner
        for fault, expected in ((runner.Stop(runner.FAILED, "the build daemon did not answer"), runner.FAILED), (runner.Stop(runner.LIMITED, "ended"), runner.LIMITED)):
            self.fault = fault
            status, out, err, _ = self.run_conform("--regressions", "--modules", "Model")
            self.assertEqual((status, out), (expected, ""), err)
            self.assertIn(fault.message, err)
        self.fault = None

    def test_a_command_line_for_the_cases_alone_that_cannot_be_used_is_refused(self):
        self.failing()
        for flags in (["--ratchet"], ["--gate"], ["--holdout"], ["--baseline"], ["--verify-judges"], ["--selftest"], ["--no-write"], ["--record"], ["--verbose"],
                      ["--filter", "Model"], ["--root", self.tree.root], ["--results", self.tree.root], ["--discard", "Model/Area/name"], ["--timeout", "5"],
                      ["--fuzz", "Model"], ["--check"], ["--seeds", "0", "1"], ["--input", "x"], ["--output", "x"],
                      ["--modules", "Model/Area"], ["--modules", ""], ["--modules", "Model,"], ["--modules", "--root"], ["--modules", "9Model"]):
            with self.subTest(flags=flags):
                status, out, err, calls = self.run_conform("--regressions", *flags)
                self.assertEqual((status, out, calls), (2, "", []), err)

    def test_the_real_command_asks_for_a_build_of_this_tree(self):
        # The command line as a process: under test the runner refuses to build the repository,
        # which shows that the cases would have been built; without cases nothing is asked for.
        done = subprocess.run([sys.executable, "-B", CONFORM, "--regressions", "--modules", "NoModuleOfThatNameHasCases"], stdin=subprocess.DEVNULL,
                              capture_output=True, text=True, env=dict(os.environ, NASHI_CONFORM_SELFTEST="1"), timeout=120)
        self.assertEqual((done.returncode, done.stdout), (0, "conform: regression cases: none of NoModuleOfThatNameHasCases\n"), done.stderr)
        done = subprocess.run([sys.executable, "-B", CONFORM, "--regressions", "--ratchet"], stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=120)
        self.assertEqual((done.returncode, done.stdout), (2, ""), done.stderr)


QUEUE_CONFORM = ("#!/bin/sh\necho \"$* session=$NASHI_CONFORM_SESSION\" >> \"$CONFORM_LOG\"\n"
                 "case \" $* \" in\n"
                 "*\" --regressions \"*)\n"
                 "  for f in docs/CASES_STATUS_*; do\n"
                 "    if [ -e \"$f\" ]; then echo 'FAIL regression Mod/s1'; echo 'the cases said this' >&2; exit \"$(cat \"$f\")\"; fi\n"
                 "  done ;;\n"
                 "*\" --gate \"*)\n"
                 "  if [ -e GATE_STATUS ]; then exit \"$(cat GATE_STATUS)\"; fi ;;\n"
                 "*\" --record \"*)\n"
                 "  mkdir -p conformance/goldens/_holdout && : > conformance/PASSING.txt && : > conformance/goldens/_holdout/PASSING.txt"
                 " && echo '{\"modules\": {}}' > conformance/STATUS.json ;;\n"
                 "esac\n")
CASES_FAIL = "a regression case of conformance/regressions fails on main plus this unit (tools/conform --regressions --modules %s)"


class QueueTest(scoped.ScopeCase):
    def setUp(self):
        super().setUp()
        self.write(self.root, "tools/conform", QUEUE_CONFORM)
        self.write(self.root, "tools/check-scope", scoped.SCOPE_TOOL)
        self.tracked.append("tools/check-scope")
        self.start()

    def reached(self, groups, conform, full=False):
        with open(self.scope_answer, "w") as f:
            json.dump({"full": full, "reasons": ["x is a judge"] if full else [], "groups": groups, "conform": conform, "paths": 1}, f)

    def judged(self, name, files, area=None, removed=()):
        self.forget()
        self.commit("U/" + name, files, removed=removed)
        return self.request("U/" + name, extra=["--area", area] if area else [])

    def asked(self):
        return [arguments for arguments, _ in self.conforms()]

    def test_a_unit_without_an_area_that_reaches_modules_has_their_cases_run_by_the_queue(self):
        for conform in (["Mod"], ["Else", "Mod", "Other"]):
            with self.subTest(conform=conform):
                self.reached(["swift"], conform)
                result = self.judged("unit" + "".join(conform), {"".join(conform) + ".txt": "unit\n"})
                self.assertMerged(result)
                self.assertEqual(self.asked(), ["--regressions --modules " + ",".join(conform)])
                self.assertEqual(result["regressions"], "queue")
                # After `make check`, and in its session.
                self.assertEqual([full for full, _ in self.checks()], [False])
                self.assertEqual({session for _, session in self.checks()}, {session for _, session in self.conforms()})

    def test_a_case_that_fails_sends_the_unit_back(self):
        self.reached(["swift"], ["Else", "Mod"])
        before = self.main_sha()
        result = self.judged("a", {"docs/CASES_STATUS_a": "1\n"})
        self.assertSendback(result, before)
        self.assertEqual((result["reason"], result["regressions"], result["scope"]), (CASES_FAIL % "Else,Mod", "queue", "lint swift conform=Else,Mod"))
        self.assertIn("FAIL regression Mod/s1", result["detail"])
        self.assertIn("the cases said this", result["detail"])
        self.assertEqual(self.asked(), ["--regressions --modules Else,Mod"])
        self.assertEqual(len(self.checks()), 1)
        with open(os.path.join(self.root, "harness", "state", "merge-log.jsonl")) as f:
            logged = json.loads(f.read().splitlines()[-1])
        self.assertEqual((logged["status"], logged["judged"], logged["regressions"]), ("sendback", True, "queue"))

    def test_cases_that_gave_no_verdict_lose_the_request_and_never_merge_it(self):
        self.reached(["swift"], ["Mod"])
        before = self.main_sha()
        for index, status in enumerate((2, 3, 6, 70, 139)):
            with self.subTest(status=status):
                result = self.judged("case%d" % index, {"docs/CASES_STATUS_%d" % index: "%d\n" % status})
                self.assertLost(result, before)
                self.assertIn("the regression cases gave no verdict: tools/conform --regressions --modules Mod exited with status %d " % status, result["reason"])
                self.assertIn("the cases said this", result["detail"])
                self.assertEqual((result["regressions"], result["scope"]), ("queue", "lint swift conform=Mod"))

    def test_a_tree_without_the_comparator_cannot_have_its_cases_judged(self):
        self.reached(["swift"], ["Mod"])
        before = self.main_sha()
        result = self.judged("gone", {}, removed=("tools/conform",))
        self.assertLost(result, before)
        self.assertIn("tools/conform does not exist, so the regression cases", result["reason"])
        self.assertEqual(self.asked(), [])

    def test_a_check_that_fails_runs_no_case(self):
        self.reached(["swift"], ["Mod"])
        before = self.main_sha()
        result = self.judged("a", {"FAIL_CHECK": "x\n"})
        self.assertSendback(result, before)
        self.assertEqual((result["reason"], self.asked()), ("make check failed on main plus this unit", []))

    def test_with_an_area_the_gate_runs_the_cases_and_the_queue_does_not_run_them_again(self):
        self.reached(["swift"], ["Else"])
        result = self.judged("a", {"docs/CASES_STATUS_a": "1\n"}, area="Mod/Area")  # nothing asks for the cases alone
        self.assertMerged(result)
        self.assertEqual(self.asked(), ["--gate --holdout --filter Mod/Area --modules Else,Mod", "--record --holdout --modules Else,Mod"])
        self.assertEqual(result["regressions"], "gate")
        before = self.main_sha()
        result = self.judged("b", {"GATE_STATUS": "1\n"}, area="Mod/Area")
        self.assertSendback(result, before)
        self.assertEqual((result["reason"], result["regressions"]), ("the conformance gate failed for Mod/Area", "gate"))

    def test_the_ratchet_without_modules_runs_the_cases_and_the_queue_does_not_run_them_again(self):
        for name, conform, full, area, expected in (("full", "*", True, None, []), ("every", "*", False, None, []),
                                                    ("fullarea", "*", True, "Mod/Area", ["--gate --holdout --filter Mod/Area", "--record --holdout"]),
                                                    ("everyarea", "*", False, "Mod/Area", ["--gate --holdout --filter Mod/Area", "--record --holdout"])):
            with self.subTest(unit=name):
                self.reached(["swift"], conform, full=full)
                result = self.judged(name, {name + ".txt": "unit\n", "docs/CASES_STATUS_" + name: "1\n"}, area=area)
                self.assertMerged(result)
                self.assertEqual((self.asked(), result["regressions"]), (expected, "make check"))
                self.assertEqual([was_full for was_full, _ in self.checks()], [full])

    def test_a_unit_that_reaches_no_probe_reaches_no_case(self):
        self.reached(["harness"], None)
        result = self.judged("a", {"docs/CASES_STATUS_a": "1\n"})
        self.assertMerged(result)
        self.assertEqual((self.asked(), result["regressions"]), ([], "not reached"))
        # With an area the gate is asked for the area's module, and runs that module's cases.
        result = self.judged("b", {"b.txt": "unit\n"}, area="Mod/Area")
        self.assertMerged(result)
        self.assertEqual(self.asked(), ["--gate --holdout --filter Mod/Area --modules Mod", "--record --holdout --modules Mod"])
        self.assertEqual(result["regressions"], "gate")


class RealQueueTest(scoped.RealScopeTest):
    """The real tools/check-scope as main's tool: where the cases and the fuzzers themselves change."""

    def setUp(self):
        super().setUp()
        self.write(self.root, "tools/conform", QUEUE_CONFORM)
        self.git(self.root, "commit", "-q", "-m", "a comparator that tells the cases from the gate", "--", "tools/conform")
        self.git(self.shard, "merge", "-q", "--ff-only", "main")

    def test_a_unit_of_regression_cases_or_of_a_fuzzer_is_judged_in_full_by_rule(self):
        case = json.dumps({"regression": 1, "module": "Mid", "case": {"id": "s1", "ops": []}, "expected": {"kind": "value", "value": []}})
        for name, files, rule in (("cases", {"conformance/regressions/Mid/s1.json": case}, "conformance/regressions/**"),
                                  ("interpreter", {"fuzz/Mid/Interpreter.swift": "// interpreter\n"}, "fuzz/**"),
                                  ("minimizer", {"fuzz/minimize/fuzzlib.py": "# machinery\n"}, "fuzz/**"),
                                  ("both", {"conformance/regressions/Mid/s2.json": case, "Sources/Mid/File.swift": "// fixed\n"}, "conformance/regressions/**")):
            with self.subTest(unit=name):
                result, checks, conforms = self.judged(name, files)
                self.assertEqual((result["scope"], checks, conforms, result["regressions"]), ("full", [True], [], "make check"))
                path = [name for name in files if not name.startswith("Sources/")][0]
                self.assertIn("%s is a judge or what the judges rest on (%s)" % (path, rule), result["scope_reason"])
                self.assertNotIn("no rule covers", result["scope_reason"])

    def test_a_source_of_a_module_has_the_cases_of_what_it_reaches_run(self):
        result, checks, conforms = self.judged("mid", {"Sources/Mid/File.swift": "// changed\n"})
        self.assertEqual((result["scope"], checks, conforms, result["regressions"]),
                         ("lint swift conform=Mid,Top", [False], ["--regressions --modules Mid,Top"], "queue"))
        # The same kind of unit on a tree in which a case fails: sent back by the queue itself.
        self.forget()
        self.commit("U/broken", {"Sources/Mid/File.swift": "// broken\n", "docs/CASES_STATUS_broken": "1\n"})
        before = self.main_sha()
        result = self.request("U/broken")
        self.assertSendback(result, before)
        self.assertEqual((result["reason"], result["scope"]), (CASES_FAIL % "Mid,Top", "lint swift conform=Mid,Top"))
        self.assertEqual([arguments for arguments, _ in self.conforms()], ["--regressions --modules Mid,Top"])

    # The tests of the class this one extends are run where it is defined.
    test_units_of_each_kind_are_judged_for_what_they_reach = None
    test_a_judge_and_a_path_no_rule_covers_are_judged_in_full = None


if __name__ == "__main__":
    unittest.main()
