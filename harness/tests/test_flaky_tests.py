#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Check the quarantine list and judge output against check-signature.md."""
from contextlib import redirect_stdout
import io
import json
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
COMMAND = "python3 harness/tests/test_long_run.py"
CASE = "test_a (__main__.Example.test_a)"
OTHER = "test_b (__main__.Example.test_b)"
REPAIR = "harness/repair-a"
ENTRY = f"{COMMAND}\t{CASE}\t{REPAIR}\n"


class FlakyCheckTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        for name in ("tools/check", "tools/lint-integrity", "harness/check_details.py",
                     "harness/check-signature", "harness/flaky_tests.py", "harness/holdout_names.py",
                     "harness/check_worker.py", "harness/checkout_env.py"):
            path = self.root / name
            path.parent.mkdir(exist_ok=True)
            shutil.copy2(ROOT / name, path)
        for path in ("conformance/probes", "conformance/holdout", ".claude/hooks",
                     "harness/git-hooks", "fuzz/Combine", "fuzz/minimize/tests"):
            (self.root / path).mkdir(parents=True)
        self.list = self.root / "harness/flaky-tests.txt"
        self.list.write_text(ENTRY)
        self.git("init", "-q", "-b", "main")
        self.git("add", "--", "harness/flaky-tests.txt")
        self.git("-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                 "commit", "-qm", "baseline")

    def git(self, *args):
        subprocess.run(["git", *args], cwd=self.root, check=True, capture_output=True)

    def invoke(self, *command):
        return subprocess.run(command, cwd=self.root, capture_output=True, text=True)

    def report(self, output, command=COMMAND, other=None):
        # Exercise the check's actual accounting and output with bounded stand-in command results.
        with patch.object(subprocess, "check_output", return_value=str(self.root)), \
                patch.object(sys, "path", list(sys.path)), patch.object(sys, "dont_write_bytecode", True):
            check = runpy.run_path(str(self.root / "tools/check"))
        main = check["main"]
        failures = {command: output}
        if other:
            failures[check["SUITES"]] = other
        ran = []

        def phase(name, commands, phases):
            ran.extend(commands)
            return [(item, int(item in failures), failures.get(item, "")) for item in commands]

        stdout = io.StringIO()
        with patch.dict(main.__globals__, phase=phase, step=lambda name: (name, 0, ""),
                        git=lambda *args, check=False: "main" if args[0] == "symbolic-ref" else ""), \
                patch.dict("os.environ", FULL="1"), patch.object(sys, "argv", ["tools/check"]), redirect_stdout(stdout):
            status = main()
        self.assertIn(command, ran)
        return status, stdout.getvalue()

    def test_listed_subtest_passes_and_is_printed(self):
        status, report = self.report(f"FAIL: {CASE} (delay=1)\nFAIL: {CASE} (delay=2)\n")
        self.assertEqual(status, 0)
        self.assertIn(f"make check: QUARANTINED (flaky): {COMMAND}: {CASE}", report.splitlines())
        self.assertEqual(report.splitlines()[-1], "make check: ok")

    def test_mixed_failure_keeps_both_cases_in_signature(self):
        status, report = self.report(f"FAIL: {CASE} (delay=1)\nERROR: {OTHER}\n")
        self.assertEqual(status, 1)
        self.assertNotIn("QUARANTINED", report)
        output = self.root / "report"
        output.write_text(report)
        # Derive units independently of the check's exit and printed summary.
        signature = self.invoke("harness/check-signature", "report")
        self.assertEqual(signature.returncode, 0, signature.stderr)
        self.assertEqual(json.loads(signature.stdout), {"units": [[COMMAND, CASE], [COMMAND, OTHER]]})

    def test_replay_uses_the_target_checkouts_list(self):
        (self.root / "harness/env.sh").touch()
        limited = self.root / "harness/limited"
        limited.write_text('#!/bin/sh\nexec "$@"\n')
        limited.chmod(0o755)
        test = self.root / COMMAND.split()[1]
        test.parent.mkdir()
        test.write_text(f"print({f'FAIL: {CASE}'!r})\nraise SystemExit(1)\n")
        args = [sys.executable, "-I", "-S", "-B", "harness/check_worker.py", "item"]
        request = json.dumps({COMMAND: [f"FAIL: {CASE}"]})
        for listed, expected in ((True, [COMMAND, 0, ""]), (False, [COMMAND, 1, f"FAIL: {CASE}\n"])):
            with self.subTest(listed=listed):
                self.list.write_text(ENTRY if listed else "")
                done = subprocess.run(args, cwd=self.root, input=request, capture_output=True, text=True)
                self.assertEqual((done.returncode, done.stderr), (0, ""))
                self.assertEqual(json.loads(done.stdout), {"version": 1, "status": "results", "results": [expected]})

    def test_unnamed_failure_fails(self):
        status, report = self.report("The runner failed.\n")
        self.assertEqual(status, 1)
        self.assertIn(f"make check: FAILED (status 1): {COMMAND}", report.splitlines())

    def test_quarantined_command_has_no_units_alongside_another_failure(self):
        python_log = f"FAIL: {CASE} (delay=1)\n"
        suite_log = "check-suites: failed test case ExampleTests.test_failure\n"
        status, report = self.report(python_log, other=suite_log)
        self.assertEqual(status, 1)
        self.assertIn(f"make check: QUARANTINED (flaky): {COMMAND}: {CASE}", report.splitlines())
        (self.root / "report").write_text(report)
        signature = self.invoke("harness/check-signature", "report")
        self.assertEqual(signature.returncode, 0, signature.stderr)
        self.assertEqual(json.loads(signature.stdout), {"units": [[self.suites(), "ExampleTests.test_failure"]]})

    def suites(self):
        with patch.object(subprocess, "check_output", return_value=str(self.root)), \
                patch.object(sys, "path", list(sys.path)), patch.object(sys, "dont_write_bytecode", True):
            return runpy.run_path(str(self.root / "tools/check"))["SUITES"]

    def test_xctest_suite_summary_only_excuses_a_named_case(self):
        command = self.suites()
        self.list.write_text(f"{command}\tExampleTests.test_failure\t{REPAIR}\n")
        summary = "check-suites: the suite ExampleTests did not pass (log test.log)\n"
        status, report = self.report("check-suites: failed test case ExampleTests.test_failure\n" + summary,
                                     command=command)
        self.assertEqual(status, 0)
        self.assertIn(f"make check: QUARANTINED (flaky): {command}: ExampleTests.test_failure", report.splitlines())
        status, report = self.report(summary, command=command)
        self.assertEqual(status, 1)
        self.assertIn(f"make check: FAILED (status 1): {command}", report.splitlines())
        missing = ("check-suites: the build log shows no result for the suite ExampleTests; is its test target "
                   "still in Package.swift? (log test.log)\n")
        status, report = self.report("check-suites: failed test case ExampleTests.test_failure\n" + missing,
                                     command=command)
        self.assertEqual(status, 1)
        self.assertIn(f"make check: FAILED (status 1): {command}", report.splitlines())

    def test_missing_or_nonregular_list_refused(self):
        self.list.unlink()
        for kind in ("missing", "directory", "fifo", "symlink", "hidden", "different case"):
            with self.subTest(kind=kind):
                if kind == "directory":
                    self.list.mkdir()
                elif kind == "fifo":
                    os.mkfifo(self.list)
                elif kind in ("symlink", "hidden", "different case"):
                    other = self.list.with_name("Flaky-tests.txt" if kind == "different case" else ".flaky-tests.txt")
                    other.write_text(ENTRY)
                    if kind == "symlink":
                        self.list.symlink_to(other.name)
                ran = self.invoke("tools/check", "--validate-flaky-list")
                self.assertEqual(ran.returncode, 1, ran.stderr)
                self.assertTrue(any(line.startswith("flaky-tests: ") for line in ran.stdout.splitlines()))
                if kind == "directory":
                    self.list.rmdir()
                elif kind in ("fifo", "symlink"):
                    self.list.unlink()

    def test_protected_command_refused_by_both_judges(self):
        for command in ("tools/claudemd-check", "tools/lint-integrity", "tools/hook-test",
                        "tools/build --build-tests", "tools/conform --changed Foundation",
                        "python3 harness/tests/test_dispatch.py", "python3 .claude/hooks/test_hook.py",
                        "python3 harness/git-hooks/test_hook.py"):
            with self.subTest(command=command):
                self.list.write_text(f"{command}\t{CASE}\t{REPAIR}\n")
                for judge in ("tools/check", "tools/lint-integrity"):
                    ran = self.invoke(judge)
                    self.assertEqual(ran.returncode, 1, ran.stderr)
                    self.assertTrue(any(line.endswith(f"command cannot be quarantined: {command}")
                                        for line in ran.stdout.splitlines()), ran.stdout)

    def test_malformed_entries_fail_integrity_lint(self):
        for entry in (ENTRY.rstrip("\n"), ENTRY + ENTRY, ENTRY.replace(REPAIR, "../repair"),
                      ENTRY.replace(REPAIR, "two words"), ENTRY.replace("\t", " ")):
            with self.subTest(entry=entry):
                self.list.write_text(entry)
                ran = self.invoke("tools/lint-integrity")
                self.assertEqual(ran.returncode, 1, ran.stderr)
                self.assertTrue(ran.stdout.startswith("lint-integrity: harness/flaky-tests.txt"), ran.stdout)

    def test_valid_repair_item_ids_accept_both_component_forms(self):
        for repair in ("harness/repair", "Foundation/NSArray", "0/1", "A_0.+-/1_b.+-"):
            with self.subTest(repair=repair):
                self.list.write_text(ENTRY.replace(REPAIR, repair))
                ran = self.invoke("tools/check", "--validate-flaky-list")
                self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (0, "", ""))

    def test_invalid_repair_item_ids_refused_by_both_judges(self):
        for repair in ("repair", "harness/nested/repair", "harness//repair", "/repair", "harness/", "",
                       "_harness/repair", "harness/-repair", "harness/repair!", "harness/répair"):
            self.list.write_text(ENTRY.replace(REPAIR, repair))
            for judge, prefix in (("tools/check", "flaky-tests"),
                                  ("tools/lint-integrity", "lint-integrity")):
                with self.subTest(repair=repair, judge=judge):
                    ran = self.invoke(judge)
                    self.assertEqual(ran.returncode, 1, ran.stderr)
                    self.assertIn(f"{prefix}: harness/flaky-tests.txt:1: invalid repair item id: {repair!r}",
                                  ran.stdout.splitlines())

    def test_branch_cannot_add_or_remove_another_items_entry(self):
        self.git("switch", "-qc", "item/harness_other")
        self.list.write_text(ENTRY + f"{COMMAND}\t{OTHER}\t{REPAIR}\n")
        ran = self.invoke("tools/check", "--validate-flaky-list")
        self.assertEqual(ran.returncode, 1, ran.stderr)
        self.assertIn(f"flaky-tests: harness/flaky-tests.txt: only main may add an entry: {COMMAND}: {OTHER}",
                      ran.stdout.splitlines())
        self.list.write_text("")
        ran = self.invoke("tools/check", "--validate-flaky-list")
        self.assertEqual(ran.returncode, 1, ran.stderr)
        self.assertIn(f"flaky-tests: harness/flaky-tests.txt: only {REPAIR} may remove the entry: {COMMAND}: {CASE}",
                      ran.stdout.splitlines())

    def test_untouched_branch_passes_after_main_adds_or_removes_entries(self):
        self.git("branch", "item/harness_other")
        for change, content in (
            ("addition", ENTRY + f"{COMMAND}\t{OTHER}\t{REPAIR}\n"),
            ("removal", ""),
        ):
            with self.subTest(change=change):
                self.git("switch", "-q", "main")
                self.list.write_text(content)
                self.git("-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                         "commit", "-qm", change, "--", "harness/flaky-tests.txt")
                self.git("switch", "-q", "item/harness_other")
                ran = self.invoke("tools/check", "--validate-flaky-list")
                self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (0, "", ""))

    def test_repair_item_can_remove_its_entry(self):
        self.git("switch", "-qc", "item/harness_repair-a")
        self.list.write_text("")
        ran = self.invoke("tools/check", "--validate-flaky-list")
        self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (0, "", ""))


if __name__ == "__main__":
    unittest.main()
