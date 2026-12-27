#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import io
import os
import runpy
import signal
import subprocess
import time
from pathlib import Path
import sys
from types import SimpleNamespace
import tempfile
from threading import Barrier
import unittest
from unittest.mock import MagicMock, patch

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import early_check
import check_events
import preland_tests
import land_trial
from case_said import CASE_LINES
from check_details import CASE_SAID, PYTHON_ACCOUNT, UNITTEST_BAR, details
from checkout_env import checkout_env, tests_env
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
            "    def test_failure(self):\n"
            "        class Inner(unittest.TestCase):\n"
            "            def test_example(self): self.fail('expected inner failure')\n"
            "        unittest.TextTestRunner().run(unittest.defaultTestLoader.loadTestsFromTestCase(Inner))\n"
            "        self.fail('first test fails')\n"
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
                self.assertEqual([(row["kind"], row["case"]) for row in records], [("python", CASE)])
                self.assertIn("AssertionError: first test fails", records[0]["diagnostic"])
                self.assertNotIn("expected inner failure", records[0]["diagnostic"])
                self.assertIsNone(process.poll(), "the test command must still be running")
                check = early_check.Check(self.tree, [early_check.python_file(PYTHON)], [PYTHON],
                                          set(), set(), self.signal)
                with patch.object(early_check, "HoldoutNames") as held:
                    held.return_value.named.return_value = False
                    held.return_value.safe.side_effect = lambda value: value
                    check.report((PYTHON, 1, records[0]["diagnostic"]), set, partial=True)
                notice = early_check.read_notice(self.signal)
                self.assertEqual(notice["pending"], [PYTHON])
                self.assertIn("AssertionError: first test fails", notice["body"])
            finally:
                if process.poll() is None:
                    process.terminate()
                process.wait(timeout=HANG_LIMIT)

    def test_in_parts_reports_a_case_before_the_rest_of_its_part_finishes(self):
        script = self.tree / "test_demo.py"
        parts = Path(__file__).resolve().parent
        script.write_text(
            "import os, sys, time, unittest\n"
            f"sys.path.insert(0, {str(parts)!r})\n"
            "import in_parts\n"
            "def setUpModule(): pass\n"
            "class Demo(unittest.TestCase):\n"
            "    def test_failure(self): self.fail('part failure')\n"
            "    def test_still_running(self):\n"
            "        open('next-case', 'w').close()\n"
            "        time.sleep(float(os.environ['CASE_WAIT']))\n"
            "if __name__ == '__main__': in_parts.main()\n"
        )
        with tempfile.NamedTemporaryFile(dir=self.tree) as events, tempfile.TemporaryFile() as output:
            env = dict(os.environ, CASE_WAIT=str(HANG_LIMIT),
                       **{check_events.CHANNEL: events.name, check_events.TREE: str(self.tree)})
            process = subprocess.Popen([sys.executable, "-B", check_events.__file__, str(script)],
                                       cwd=self.tree, env=env, stdout=output, stderr=output, start_new_session=True)
            try:
                deadline = time.monotonic() + HANG_LIMIT
                next_case = self.tree / "next-case"
                while time.monotonic() < deadline and process.poll() is None and not next_case.exists():
                    time.sleep(land_trial.POLL_S)
                self.assertTrue(next_case.is_file(), "the second case must have started")
                row, = check_events.records(events)
                self.assertEqual((row["kind"], row["case"]), ("python", CASE))
                self.assertIn("AssertionError: part failure", row["diagnostic"])
                self.assertIsNone(process.poll())
            finally:
                if process.poll() is None:
                    os.killpg(process.pid, signal.SIGKILL)
                process.wait(timeout=HANG_LIMIT)

    def test_live_xctest_fault_keeps_the_bounded_messages_after_the_case_name(self):
        root = Path(__file__).resolve().parents[2]
        run_stream = runpy.run_path(str(root / "tools/build"))["run_case_stream"]
        path = "Sources/Demo/Tests/NamesCanDiffer.swift"
        source = self.tree / path
        source.parent.mkdir(parents=True)
        source.touch()
        first = f"{path}:10: error: {SWIFT} : first assertion"
        last = f"{path}:20: error: {SWIFT} : second assertion"
        lines = [f"Test Case '{SWIFT}' started at now", first, "first continuation",
                 *([("重" * 300)] * CASE_LINES), last, "last continuation",
                 f"Test Case '{SWIFT}' failed (0.0 seconds)"]
        transcript = ("\n".join(lines) + "\n").encode()
        with tempfile.NamedTemporaryFile(dir=self.tree) as events:
            env = dict(os.environ, **{check_events.CHANNEL: events.name, check_events.TREE: str(root)})
            child = MagicMock(returncode=1)

            def output():
                yield from transcript.splitlines(keepends=True)
                row, = check_events.records(events)
                self.assertEqual((row["kind"], row["case"]), ("swift", SWIFT))
                self.assertGreater(Path(events.name).stat().st_size, check_events.RECORD_LIMIT)
                yield b"the next case finished\n"

            child.stdout = output()
            child.__enter__.return_value = child
            with patch.dict(os.environ, env), patch.object(subprocess, "Popen", return_value=child):
                self.assertEqual(run_stream(["runner"], env), (transcript + b"the next case finished\n", 1))
            payload = Path(events.name).read_bytes()

        check = self.check_program()
        command = check["SUITES"]
        fault = early_check.Check(str(self.tree), [path], [command], set(), set(), self.signal)
        check.update(observe=lambda result, **kwargs: fault.report(result, set, **kwargs))

        def publish(*args, env, **kwargs):
            Path(env[check_events.CHANNEL]).write_bytes(payload)
            child.poll.return_value = 1
            return child

        with patch.object(subprocess, "Popen", side_effect=publish), patch.object(early_check, "HoldoutNames") as held:
            held.return_value.named.return_value = False
            held.return_value.safe.side_effect = lambda value: value
            check["live_test"](command, ["runner"], self.tree, None, None)
        notice = early_check.read_notice(self.signal)
        self.assertEqual(notice["reason"], "changed XCTest suite")
        self.assertEqual(notice["pending"], [command])
        name, *messages = notice["body"].splitlines()
        self.assertEqual(name, f"check-suites: failed test case {SWIFT}")
        self.assertEqual(details(command, notice["body"].splitlines(), False), {SWIFT})
        self.assertEqual(len(messages), CASE_LINES)
        self.assertEqual(messages[:2], [CASE_SAID + first, CASE_SAID + "first continuation"])
        self.assertEqual(messages[-2:], [CASE_SAID + last, CASE_SAID + "last continuation"])

    def test_wrong_checkout_cannot_report_to_the_channel(self):
        with tempfile.NamedTemporaryFile(dir=self.tree) as events:
            env = {check_events.CHANNEL: events.name, check_events.TREE: str(self.tree)}
            with patch.dict(os.environ, env):
                check_events.send("python", CASE, tree=self.tree / "other")
            self.assertEqual(list(check_events.records(events, complete=True)), [])

    def test_live_build_python_fault_keeps_first_lines_and_long_final_assertion(self):
        root = Path(__file__).resolve().parents[2]
        runner = runpy.run_path(str(root / "Tests/NashiBuildTests/run_tests.py"))

        class Fixture(unittest.TestCase):
            def test_failure(self):
                pass

            def id(self):
                return "test_example.Fixture.test_failure"

            def __str__(self):
                return "test_failure (test_example.Fixture.test_failure)"

        test = Fixture("test_failure")
        case = str(test)
        first = "Traceback (most recent call last):"
        last = "AssertionError: 'needle' absent from '" + "重 " * check_events.RECORD_LIMIT + "end of output'"
        trace = "\n".join([first, "first frame", *(["middle frame"] * CASE_LINES), last, ""])
        check = self.check_program()
        command = check["SUITES"]
        fault = early_check.Check(str(self.tree), ["Tests/NashiBuildTests/test_example.py"], [command],
                                  set(), set(), self.signal)
        check.update(observe=lambda result, **kwargs: fault.report(result, set, **kwargs))

        def publish(*args, env, **kwargs):
            result = runner["Result"](io.StringIO(), lambda **entry: None)
            result.failures.append((test, trace))
            with patch.dict(os.environ, dict(env, **{check_events.TREE: str(root)})):
                result.drain()
            child = MagicMock(returncode=1)
            child.__enter__.return_value = child
            child.poll.return_value = 1
            return child

        with patch.object(subprocess, "Popen", side_effect=publish), patch.object(early_check, "HoldoutNames") as held:
            held.return_value.named.return_value = False
            held.return_value.safe.side_effect = lambda value: value
            check["live_test"](command, ["runner"], self.tree, None, None)
        notice = early_check.read_notice(self.signal)
        self.assertEqual(notice["reason"], "changed Python test")
        self.assertEqual(notice["pending"], [command])
        account, name, *messages = notice["body"].splitlines()
        self.assertEqual((account, name), (PYTHON_ACCOUNT, f"check-suites: failed test case {case}"))
        self.assertEqual(details(command, notice["body"].splitlines(), False), {case})
        self.assertEqual(len(messages), CASE_LINES)
        self.assertEqual(messages[:4], [CASE_SAID + line for line in
                                       [f"FAIL: {case}", UNITTEST_BAR, first, "first frame"]])
        self.assertTrue(messages[-1].startswith(CASE_SAID + "AssertionError: 'needle' absent from '"))
        self.assertTrue(messages[-1].endswith("end of output'"))

    def check_program(self):
        root = Path(__file__).resolve().parents[2]
        return runpy.run_path(str(root / "tools/check"))["phase"].__globals__

    def test_phase_runs_only_the_previous_cases_before_concurrent_full_commands(self):
        check = self.check_program()
        other = "tools/license-check"
        barrier = Barrier(2)
        shortlist = []

        def step(command, **kwargs):
            if command not in (PYTHON, other):
                shortlist.append(command)
                return command, 0, "OK"
            self.assertEqual(shortlist, [PYTHON + " Demo.test_failure"])
            barrier.wait(timeout=HANG_LIMIT)
            return command, 0, ""

        check.update(PRIORITY={PYTHON}, PREVIOUS={(PYTHON, CASE)}, step=step)
        self.assertEqual(check["phase"]("lint", [other, PYTHON], {}), [(other, 0, ""), (PYTHON, 0, "")])

    def test_live_step_writes_the_pending_signal_with_the_python_error(self):
        entry = self.tree / early_check.python_file(PYTHON)
        entry.parent.mkdir(parents=True)
        entry.write_text(
            "import unittest\n"
            "class Demo(unittest.TestCase):\n"
            "    def test_failure(self): raise RuntimeError('fixture error')\n"
            "unittest.main()\n"
        )
        harness = self.tree / "harness"
        (harness / "check_events.py").symlink_to(Path(check_events.__file__).resolve())
        limited = harness / "limited"
        limited.write_text('#!/bin/sh\nexec "$@"\n')
        limited.chmod(0o755)
        check = self.check_program()
        fault = early_check.Check(str(self.tree), [early_check.python_file(PYTHON)], [PYTHON],
                                  set(), set(), self.signal)
        # The landing watcher normally terminates the check after the handoff.
        check.update(EARLY=fault, observe=lambda result, partial=False: fault.report(result, set, partial))
        with patch.object(early_check, "HoldoutNames") as held:
            held.return_value.named.return_value = False
            held.return_value.safe.side_effect = lambda value: value
            _, status, _ = check["step"](PYTHON, cwd=self.tree)
        self.assertEqual(status, 1)
        notice = early_check.read_notice(self.signal)
        self.assertEqual(notice["pending"], [PYTHON])
        self.assertIn(f"ERROR: {CASE}", notice["body"])
        self.assertIn("RuntimeError: fixture error", notice["body"])

    def test_shortlist_ignores_a_unittest_loader_error(self):
        check = self.check_program()
        check.update(PREVIOUS={(PYTHON, CASE)}, EARLY=object(), observe=MagicMock(),
                     step=MagicMock(return_value=(PYTHON, 1, "ERROR: Demo (unittest.loader._FailedTest.Demo)")))
        check["first_cases"](PYTHON, None)
        check["step"].assert_called_once()
        check["observe"].assert_not_called()

    def test_loader_error_for_a_removed_case_cannot_end_check(self):
        error = "ERROR: Removed (unittest.loader._FailedTest.Removed)"
        self.assertIsNone(self.check(PYTHON, error, changed=[early_check.python_file(PYTHON)]))

    def test_unchanged_python_rule_ends_for_a_changed_path(self):
        for path, message in (("test_hang_limits.py", "timeout="),
                              ("test_record_files.py", "names docs/known-gaps/Demo.md")):
            with self.subTest(rule=path):
                self.signal.unlink(missing_ok=True)
                command = "python3 -B harness/tests/" + path
                diagnostic = f"FAIL: {CASE}\nTraceback (most recent call last):\nAssertionError: ['{SOURCE}:7: {message}']"
                notice = self.check(command, diagnostic, changed=[SOURCE])
                self.assertEqual(notice["reason"], "tree rule names a changed path")
                self.assertIn(f"{SOURCE}:7:", notice["body"])

    def test_live_case_escapes_nul_and_keeps_the_failure_after_truncation(self):
        with tempfile.NamedTemporaryFile(dir=self.tree) as events:
            env = {check_events.CHANNEL: events.name, check_events.TREE: str(self.tree)}
            diagnostic = f"ERROR: {CASE}\n" + '重"\\' * check_events.RECORD_LIMIT + "\nAssertionError: path\0status"
            with patch.dict(os.environ, env):
                check_events.send("python", CASE, diagnostic, tree=self.tree)
            self.assertLessEqual(Path(events.name).stat().st_size, check_events.RECORD_LIMIT)
            row, = check_events.records(events, complete=True)
            self.assertEqual(row["case"], CASE)
            self.assertTrue(row["diagnostic"].startswith(f"ERROR: {CASE}\n"))
            self.assertIn("[earlier diagnostic omitted]", row["diagnostic"])
            self.assertIn(r"AssertionError: path\0status", row["diagnostic"])
            self.assertNotIn("\0", row["diagnostic"])

    def test_checkout_and_self_test_environments_drop_the_landing_handoff(self):
        with patch.dict(os.environ, {early_check.STATE: "outside.json", early_check.SIGNAL: "outside-signal.json"}):
            for environment in (checkout_env(self.tree), tests_env(self.tree)):
                self.assertNotIn(early_check.STATE, environment)
                self.assertNotIn(early_check.SIGNAL, environment)

    def test_changed_helper_schedules_its_test_subclass(self):
        before = """class Helper(unittest.TestCase):
    def setUp(self): self.value = 1
class Case(Helper):
    def test_value(self): self.assertTrue(self.value)
class Unrelated(unittest.TestCase):
    def test_other(self): pass
"""
        after = before.replace("value = 1", "value = 2")
        self.assertEqual(preland_tests.changed_test_classes(before, after), ["Case"])

    def test_changed_standalone_toolchain_and_oracle_tests_are_selected(self):
        paths = ["toolchain/tests/test_fetch.py", "oracle/OracleHost/pytests/test_run.py"]
        for path in paths:
            test = self.tree / path
            test.parent.mkdir(parents=True, exist_ok=True)
            test.touch()
        check = dict(self.check_program(), WT=str(self.tree))
        with patch.object(preland_tests, "state", return_value=(None, 0, set())), \
                patch.object(preland_tests, "bounded", return_value=(0, "OK", 1.0)):
            rows = check["preland_extra"](check, paths, [], MagicMock())
        self.assertEqual({command: (status, body) for command, status, body in rows}, {
            "python3 toolchain/tests/test_fetch.py": (0, "OK"),
            "python3 oracle/OracleHost/pytests/test_run.py": (0, "OK"),
            "tools/check --preland-budget": (0, "preland-lints: extra test processor seconds: 2.00\n"),
        })

    def test_previous_self_tests_retry_and_unselectable_long_file_is_reported(self):
        check = dict(self.check_program(), WT=str(self.tree))
        hook = "tools/hook-test"
        commands = {"tools/gen-registry --self-test", "tools/clone-apps --self-test",
                    "conformance/ProbeKit/check-suites --self-test", check["FUZZ_TESTS"], hook}
        long_file = "python3 harness/tests/test_dispatch.py"
        previous = {(command,) for command in commands | {long_file}}
        previous.add((check["BUILD"],))

        def bounded(argv, tree, budget):
            return (1, "hook still fails", 1.0) if argv == (hook,) else (0, "OK", 1.0)

        with patch.object(preland_tests, "state", return_value=(None, 0, previous)), \
                patch.object(preland_tests, "bounded", side_effect=bounded):
            rows = check["preland_extra"](check, [], [], lambda rows, tests, check: rows)
        budget = rows.pop()
        self.assertEqual({command for command, _, _ in rows}, commands)
        self.assertEqual([row for row in rows if row[1]], [(hook, 1, "hook still fails")])
        self.assertEqual(budget, ("tools/check --preland-budget", 0,
                                 "preland-lints: extra test processor seconds: 5.00\n"
                                 f"preland-lints: left to make check: {long_file} (no individually selectable case)\n"
                                 f"preland-lints: left to make check: {check['BUILD']} (no standalone pre-landing command)\n"))

    def test_discovery_failure_ends_for_the_changed_test_module(self):
        case = "test_failure (test_example.Demo.test_failure)"
        for command, roots in early_check.DISCOVERY_ROOTS.items():
            for root in roots:
                with self.subTest(command=command, root=root):
                    self.signal.unlink(missing_ok=True)
                    path = f"{root}/test_example.py"
                    file = self.tree / path
                    file.parent.mkdir(parents=True, exist_ok=True)
                    file.touch()
                    try:
                        self.assertIsNone(self.check(command, "FAIL: " + case, changed=[SOURCE]))
                        notice = self.check(command, "FAIL: " + case, changed=[path])
                        self.assertEqual(notice["reason"], "changed Python test")
                        self.assertEqual(notice["unit"], case)
                    finally:
                        file.unlink()

    def test_ambiguous_discovery_case_does_not_end_the_landing(self):
        command = early_check.CONFORM_SELFTEST
        paths = [f"{root}/test_example.py" for root in early_check.DISCOVERY_ROOTS[command]]
        for path in paths:
            file = self.tree / path
            file.parent.mkdir(parents=True)
            file.touch()
        self.assertIsNone(self.check(command, "FAIL: test_failure (test_example.Demo.test_failure)",
                                     changed=paths[:1]))

    def test_changed_discovery_files_are_run_or_named_in_preland(self):
        check = dict(self.check_program(), WT=str(self.tree))
        conform_path = "tools/comparator/test_compare.py"
        fuzz_path = "fuzz/minimize/tests/test_fuzz.py"
        for path in (conform_path, fuzz_path):
            file = self.tree / path
            file.parent.mkdir(parents=True)
            file.touch()
        with patch.object(preland_tests, "state", return_value=(None, 0, set())), \
                patch.object(preland_tests, "bounded", return_value=(0, "OK", 1.0)):
            rows = check["preland_extra"](check, [conform_path, fuzz_path], [], MagicMock())
        self.assertEqual(rows, [
            (check["FUZZ_TESTS"] + " -p test_fuzz.py", 0, "OK"),
            ("tools/check --preland-budget", 0,
             "preland-lints: extra test processor seconds: 1.00\n"
             f"preland-lints: left to make check: {conform_path} (tools/conform --selftest discovery run)\n"),
        ])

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
