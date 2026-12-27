#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import os
import runpy
import subprocess
import time
from pathlib import Path
import sys
from types import SimpleNamespace
import tempfile
import unittest
from unittest.mock import MagicMock, patch

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import early_check
import check_events
import preland_tests
import land_trial
from hang_limit import HANG_LIMIT

PYTHON = "python3 -B harness/tests/test_demo.py"
CASE = "test_failure (__main__.Demo.test_failure)"
SUITES = "conformance/ProbeKit/check-suites Demo"
SWIFT = "Demo.testFailure"
LINT = "tools/lint-integrity"
SOURCE = "Sources/Demo/Source.swift"


class EarlyCheckTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.tree = Path(directory.name)
        self.signal = self.tree / "fault.json"

    def check(self, command, body, *, changed=(), previous=(), entries=(), late=(), status=1):
        check = early_check.Check(self.tree, changed, [command, "tools/build --build-tests"],
                                  set(entries), set(previous), self.signal)
        with patch.object(early_check, "HoldoutNames") as held:
            held.return_value.named.return_value = False
            held.return_value.safe.side_effect = lambda value: value
            check.report((command, status, body), lambda: set(late))
        if self.signal.exists():
            return early_check.read_notice(self.signal)
        return None

    def test_owned_python_case_ends_and_names_the_unanswered_command(self):
        notice = self.check(PYTHON, "FAIL: " + CASE, changed=[early_check.python_file(PYTHON)])
        self.assertEqual(notice["unit"], CASE)
        self.assertEqual(notice["pending"], ["tools/build --build-tests"])
        self.assertEqual(notice["reason"], "changed Python test")

    def test_owned_swift_case_ends(self):
        path = "Sources/Demo/Tests/NamesCanDiffer.swift"
        source = self.tree / path
        source.parent.mkdir(parents=True)
        source.touch()
        body = f"{source}:1: error: {SWIFT} : failed\ncheck-suites: failed test case {SWIFT}"
        notice = self.check(SUITES, body, changed=[path])
        self.assertEqual(notice["reason"], "changed XCTest suite")

    def test_rule_naming_a_changed_path_ends(self):
        notice = self.check(LINT, f"lint-integrity: {SOURCE}: declaration missing", changed=[SOURCE])
        self.assertEqual(notice["reason"], "tree rule names a changed path")

    def test_rule_naming_a_path_with_a_similar_suffix_keeps_running(self):
        self.assertIsNone(self.check(LINT, "lint-integrity: Other/" + SOURCE + ": error", changed=[SOURCE]))

    def test_unchanged_case_keeps_running(self):
        self.assertIsNone(self.check(PYTHON, "FAIL: " + CASE, changed=[SOURCE]))

    def test_case_listed_on_main_during_check_keeps_running(self):
        self.assertIsNone(self.check(PYTHON, "FAIL: " + CASE, changed=[early_check.python_file(PYTHON)],
                                     late=[(PYTHON, CASE, "harness/repair")]))

    def test_listed_case_cannot_trigger_but_an_unlisted_case_in_the_same_file_can(self):
        other = "test_other (__main__.Demo.test_other)"
        notice = self.check(PYTHON, f"FAIL: {CASE}\nFAIL: {other}",
                            changed=[early_check.python_file(PYTHON)], entries=[(PYTHON, CASE, "harness/repair")])
        self.assertEqual(notice["unit"], other)

    def test_previous_item_failure_ends_if_it_still_fails(self):
        notice = self.check(PYTHON, "FAIL: " + CASE, previous=[(PYTHON, CASE)])
        self.assertIn("last failed landing", notice["reason"])

    def test_previous_item_failure_passing_now_keeps_running(self):
        self.assertIsNone(self.check(PYTHON, "OK", previous=[(PYTHON, CASE)], status=0))

    def test_run_record_disables_third_early_end_and_preserves_priority(self):
        with patch.dict(os.environ, {early_check.STATE: str(self.tree / "run.json")}):
            self.assertEqual(early_check.state()[1:], (0, set()))
            for count in range(1, early_check.MAX_ENDS + 1):
                self.assertTrue(early_check.can_end(early_check.state()[1]))
                early_check.save(count, {(PYTHON, CASE)})
            _, ends, previous = early_check.state()
        self.assertFalse(early_check.can_end(ends))
        self.assertEqual(previous, {(PYTHON, CASE)})

    def test_watcher_stops_a_check_that_reports_an_item_fault(self):
        code = "import pathlib, sys, time; pathlib.Path(sys.argv[1]).touch(); time.sleep(float(sys.argv[2]))"
        argv = [sys.executable, "-B", "-c", code, str(self.signal), str(HANG_LIMIT)]
        with patch.object(land_trial.subprocess, "run", return_value=SimpleNamespace(stdout="tip\n")):
            self.assertEqual(land_trial.watched(argv, self.tree, self.tree, "main", fault=self.signal),
                             (None, {"fault": True}, None))

    def test_unittest_reports_failure_before_a_later_case_can_finish(self):
        script = self.tree / "test_demo.py"
        script.write_text(
            "import sys, time, unittest\n"
            "class Demo(unittest.TestCase):\n"
            "    def test_failure(self): self.fail('first test fails')\n"
            "    def test_still_running(self): time.sleep(float(sys.argv.pop()))\n"
            "unittest.main(argv=sys.argv[:1])\n"
        )
        with tempfile.NamedTemporaryFile(dir=self.tree) as events, tempfile.TemporaryFile() as output:
            env = dict(os.environ, **{check_events.CHANNEL: events.name, check_events.TREE: str(self.tree)})
            process = subprocess.Popen([sys.executable, "-B", check_events.__file__, str(script),
                                        str(HANG_LIMIT)], cwd=self.tree, env=env, stdout=output, stderr=output)
            try:
                deadline = time.monotonic() + HANG_LIMIT
                records = []
                while time.monotonic() < deadline:
                    records = list(check_events.records(events))
                    if records or process.poll() is not None:
                        break
                    time.sleep(land_trial.POLL_S)
                self.assertEqual(records, [dict(version=1, kind="python", case=CASE, diagnostic="")])
                self.assertIsNone(process.poll(), "the test command must still be running")
                check = early_check.Check(self.tree, [early_check.python_file(PYTHON)], [PYTHON],
                                          set(), set(), self.signal)
                with patch.object(early_check, "HoldoutNames") as held:
                    held.return_value.named.return_value = False
                    held.return_value.safe.side_effect = lambda value: value
                    check.report((PYTHON, 1, "FAIL: " + records[0]["case"]), set, partial=True)
                self.assertEqual(early_check.read_notice(self.signal)["pending"], [PYTHON])
            finally:
                if process.poll() is None:
                    process.terminate()
                process.wait(timeout=HANG_LIMIT)

    def test_xctest_stream_reports_the_failed_case_and_preserves_the_transcript(self):
        root = Path(__file__).resolve().parents[2]
        run_stream = runpy.run_path(str(root / "tools/build"))["run_case_stream"]
        diagnostic = f"{SOURCE}:10: error: {SWIFT} : assertion failed"
        lines = [f"Test Case '{SWIFT}' started at now\n".encode(),
                 (diagnostic + "\n").encode(), f"Test Case '{SWIFT}' failed (0.0 seconds)\n".encode()]
        with tempfile.NamedTemporaryFile(dir=self.tree) as events:
            env = dict(os.environ, **{check_events.CHANNEL: events.name, check_events.TREE: str(root)})
            child = MagicMock(returncode=1)

            def output():
                yield from lines
                self.assertEqual(list(check_events.records(events)), [
                    dict(version=1, kind="swift", case=SWIFT, diagnostic=diagnostic)])
                yield b"the next case finished\n"

            child.stdout = output()
            child.__enter__.return_value = child
            with patch.dict(os.environ, env), patch.object(subprocess, "Popen", return_value=child):
                self.assertEqual(run_stream(["runner"], env), (b"".join(lines) + b"the next case finished\n", 1))

    def test_wrong_checkout_cannot_report_to_the_channel(self):
        with tempfile.NamedTemporaryFile(dir=self.tree) as events:
            env = {check_events.CHANNEL: events.name, check_events.TREE: str(self.tree)}
            with patch.dict(os.environ, env):
                check_events.send("python", CASE, tree=self.tree / "other")
            self.assertEqual(list(check_events.records(events, complete=True)), [])

    def test_branch_without_tests_schedules_nothing_extra(self):
        self.assertEqual(preland_tests.candidates(self.tree, [SOURCE], [PYTHON], [], set()), ([], []))

    def test_changed_test_and_previous_case_are_scheduled_in_that_order_of_priority(self):
        path = early_check.python_file(PYTHON)
        test = self.tree / path
        test.parent.mkdir(parents=True)
        test.touch()
        scheduled, deferred = preland_tests.candidates(self.tree, [path], [PYTHON], [], {(PYTHON, CASE)})
        self.assertEqual(scheduled, [(PYTHON, ("python3", "-B", path, "Demo.test_failure")),
                                     (PYTHON, ("python3", "-B", path))])
        self.assertEqual(deferred, [])


if __name__ == "__main__":
    unittest.main()
