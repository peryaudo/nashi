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
sys.path.append(str(ROOT / "harness"))
from hang_limit import HANG_LIMIT
COMMAND = "python3 harness/tests/test_long_run.py"
CASE = "test_a (__main__.Example.test_a)"
OTHER = "test_b (__main__.Example.test_b)"
REPAIR = "harness/repair-a"
PY_CASE = "test_x (test_build.BuildTests.test_x)"
PY_OTHER = "test_y (test_build.BuildTests.test_y)"
SWIFT_CASE = "NashiBuildTests.testSwiftPMBuildCommand"
ACCOUNT = f"check-suites: python tests account for {SWIFT_CASE}"
RUNNER = "Tests/NashiBuildTests/run_tests.py"
ENTRY = f"{COMMAND}\t{CASE}\t{REPAIR}\n"


class FlakyCheckTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        for name in ("tools/check", "tools/lint-integrity", "harness/check_details.py",
                     "harness/check-signature", "harness/flaky_tests.py", "harness/holdout_names.py",
                     "harness/build_kind.py", "harness/work_differences.py", "harness/listed_check.py",
                     "harness/check_worker.py", "harness/checkout_env.py",
                     "harness/case_said.py"):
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

    def test_listed_python_failure_passes_but_not_beside_an_unlisted_one(self):
        command = self.suites()
        self.list.write_text(f"{command}\t{PY_CASE}\t{REPAIR}\n")
        # The shown log also names the Swift case that the Python tests explain.
        shown = f"/w/N.swift:16: error: {SWIFT_CASE} : XCTAssertEqual failed\n"
        listed = f"{ACCOUNT}\ncheck-suites: failed test case {PY_CASE}\n{shown}"
        status, report = self.report(listed, command=command)
        self.assertEqual(status, 0)
        self.assertIn(f"make check: QUARANTINED (flaky): {command}: {PY_CASE}", report.splitlines())
        status, report = self.report(listed + f"check-suites: failed test case {PY_OTHER}\n", command=command)
        self.assertEqual(status, 1)
        self.assertNotIn("QUARANTINED", report)
        (self.root / "report").write_text(report)
        signature = self.invoke("harness/check-signature", "report")
        self.assertEqual(json.loads(signature.stdout), {"units": [[command, PY_CASE], [command, PY_OTHER]]})

    def test_listed_python_failure_does_not_excuse_an_unexplained_run(self):
        command = self.suites()
        self.list.write_text(f"{command}\t{PY_CASE}\t{REPAIR}\n")
        for more in (f"check-suites: failed test case {SWIFT_CASE}\n",
                     "check-suites: the suite BuildTests did not pass (log test.log)\n",
                     "check-suites: the build log shows no result for the suite OtherTests; is it there? (log t)\n"):
            with self.subTest(more=more):
                status, report = self.report(f"check-suites: failed test case {PY_CASE}\n{more}", command=command)
                self.assertEqual(status, 1)
                self.assertIn(f"make check: FAILED (status 1): {command}", report.splitlines())

    def test_swift_case_that_runs_the_python_tests_cannot_be_listed(self):
        for case in (SWIFT_CASE, "NashiRuntimeTests." + SWIFT_CASE):
            self.list.write_text(f"{self.suites()}\t{case}\t{REPAIR}\n")
            ran = self.invoke("tools/check", "--validate-flaky-list")
            self.assertEqual(ran.returncode, 1, ran.stderr)
            self.assertIn(f"flaky-tests: harness/flaky-tests.txt:1: the case that runs the Python tests "
                          f"cannot be quarantined: {case}", ran.stdout.splitlines())

    def runner(self, files, *args):
        directory = self.root / "suite"
        shutil.rmtree(directory, ignore_errors=True)
        (directory / "Tests/NashiBuildTests").mkdir(parents=True)
        (directory / "harness").mkdir()
        shutil.copy2(ROOT / RUNNER, directory / RUNNER)
        shutil.copy2(ROOT / "harness/check_details.py", directory / "harness/check_details.py")
        shutil.copy2(ROOT / "harness/checkout_env.py", directory / "harness/checkout_env.py")
        shutil.copy2(ROOT / "harness/hang_limit.py", directory / "harness/hang_limit.py")
        # Stands in for the command that says how many test processes run at once.
        (directory / "Sources/ObjCRuntime").mkdir(parents=True)
        (directory / "Sources/ObjCRuntime/build-frameworks").write_text("print(2)\n")
        for name, body in files.items():
            (directory / "Tests/NashiBuildTests" / name).write_text("import os, signal, unittest\n" + body)
        done = subprocess.run([sys.executable, "-B", RUNNER, *args], cwd=directory,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        verdict = [line for line in done.stderr.splitlines() if line.startswith("nashi-python-tests: ")]
        return done.returncode, verdict

    def test_runner_names_each_failed_test_and_runs_all(self):
        files = {"test_a.py": "class A(unittest.TestCase):\n"
                              "    def test_fail(self): self.fail('x')\n"
                              "    def test_timeout(self): raise TimeoutError\n"
                              "    def test_sub(self):\n"
                              "        for n in (1, 2):\n"
                              "            with self.subTest('m', n=n): self.fail('y')\n"
                              "    def test_ok(self): pass\n",
                 "test_b.py": "class B(unittest.TestCase):\n"
                              "    def test_error(self): raise OSError\n"}
        failed = [f"nashi-python-tests: failed {name} ({test})" for name, test in (
            ("test_error", "test_b.B.test_error"), ("test_fail", "test_a.A.test_fail"),
            ("test_sub", "test_a.A.test_sub"), ("test_timeout", "test_a.A.test_timeout"))]
        self.assertEqual(self.runner(files), (1, failed + ["nashi-python-tests: complete: 4 failed, each named"]))
        self.assertEqual(self.runner({"test_a.py": "class A(unittest.TestCase):\n    def test_ok(self): pass\n"}),
                         (0, []))

    def test_runner_names_nothing_for_a_run_it_cannot_account_for(self):
        passing = "class A(unittest.TestCase):\n    def test_fail(self): self.fail('x')\n"
        for name, files in (
            ("import error", {"test_a.py": passing, "test_b.py": "import absent_module\n"}),
            ("class setup", {"test_a.py": passing + "class B(unittest.TestCase):\n"
                                          "    @classmethod\n"
                                          "    def setUpClass(cls): raise OSError\n"
                                          "    def test_b(self): pass\n"}),
            ("no test", {}),
        ):
            with self.subTest(name=name):
                self.assertEqual(self.runner(files), (2, []))

    def test_runner_names_the_test_whose_process_is_killed_beside_the_other_failure(self):
        files = {"test_a.py": "class A(unittest.TestCase):\n"
                              "    def test_fail(self): self.fail('x')\n"
                              "    def test_z(self): os.kill(os.getpid(), signal.SIGKILL)\n"}
        self.assertEqual(self.runner(files), (1, ["nashi-python-tests: failed test_fail (test_a.A.test_fail)",
                                                  "nashi-python-tests: failed test_z (test_a.A.test_z)",
                                                  "nashi-python-tests: complete: 2 failed, each named"]))

    def test_runner_runs_only_the_requested_tests(self):
        files = {"test_a.py": "class A(unittest.TestCase):\n"
                              "    def test_fail(self): self.fail('x')\n"
                              "    def test_other(self): self.fail('y')\n",
                 "test_b.py": "import absent_module\n"}
        named = "nashi-python-tests: failed test_fail (test_a.A.test_fail)"
        self.assertEqual(self.runner(files, "--only", "test_a.A.test_fail"),
                         (1, [named, "nashi-python-tests: complete: 1 failed, each named"]))
        self.assertEqual(self.runner(files, "--only", "test_a.A.test_new"), (0, []))
        self.assertEqual(self.runner(files, "--only", "test_b.B.test_b"), (2, []))

    def replay(self, request, outputs):
        """The worker's answer and the commands it ran, with stand-ins for the runner and the check."""
        command = self.suites()
        (self.root / "harness/env.sh").touch()
        limited = self.root / "harness/limited"
        limited.write_text('#!/bin/sh\nexec "$@"\n')
        limited.chmod(0o755)
        log = self.root / "ran"
        log.unlink(missing_ok=True)
        for path, (status, said) in zip((RUNNER, command.split()[0]), outputs):
            script = self.root / path
            script.parent.mkdir(parents=True, exist_ok=True)
            script.write_text(f"#!/usr/bin/env python3\nimport sys\nopen('ran', 'a').write(' '.join(sys.argv) + '\\n')\n"
                              f"print({said!r}, end='')\nsys.exit({status})\n")
            script.chmod(0o755)
        done = subprocess.run([sys.executable, "-I", "-S", "-B", "harness/check_worker.py", "item"], cwd=self.root,
                              input=json.dumps({command: request}), capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((done.returncode, done.stderr), (0, ""))
        answer = json.loads(done.stdout)
        self.assertTrue(log.exists(), answer)
        return answer, log.read_text().splitlines()

    def test_replay_runs_a_python_test_alone(self):
        self.list.write_text("")
        said = f"nashi-python-tests: failed {PY_CASE}\nnashi-python-tests: complete: 1 failed, each named\n"
        answer, ran = self.replay(dict(tests=["test_build.BuildTests.test_x"], whole=False), [(1, said), (0, "")])
        self.assertEqual(ran, [f"{RUNNER} --only test_build.BuildTests.test_x"])
        self.assertEqual(answer["results"], [[self.suites(), 1,
                                              f"{ACCOUNT}\ncheck-suites: failed test case {PY_CASE}\n"]])
        answer, _ = self.replay(dict(tests=["test_build.BuildTests.test_x"], whole=False), [(0, ""), (0, "")])
        self.assertEqual(answer["results"], [[self.suites(), 0, ""]])
        for outputs in ([(2, ""), (0, "")], [(1, "Traceback\n"), (0, "")]):
            answer, _ = self.replay(dict(tests=["test_build.BuildTests.test_x"], whole=False), outputs)
            self.assertEqual(answer["status"], "error", answer)

    def test_replay_of_other_units_leaves_the_python_test_to_its_own_run(self):
        self.list.write_text("")
        whole = (f"{ACCOUNT}\ncheck-suites: failed test case {PY_CASE}\n"
                 "check-suites: failed test case ExampleTests.testA\n")
        answer, ran = self.replay(dict(tests=["test_build.BuildTests.test_x"], whole=True), [(0, ""), (1, whole)])
        self.assertEqual(len(ran), 2)
        self.assertEqual(answer["results"], [[self.suites(), 1,
                                              f"{ACCOUNT}\ncheck-suites: failed test case ExampleTests.testA\n"]])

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

    def add_on_main_meanwhile(self, branch, content):
        self.git("branch", branch)
        self.list.write_text(content)
        self.git("-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                 "commit", "-qm", "meanwhile", "--", "harness/flaky-tests.txt")
        self.git("switch", "-q", branch)
        self.assertEqual(self.list.read_text(), ENTRY)

    def test_a_case_that_main_lists_during_the_check_does_not_fail_it(self):
        self.add_on_main_meanwhile("item/harness_other", ENTRY + f"{COMMAND}\t{OTHER}\t{REPAIR}\n")
        status, report = self.report(f"FAIL: {CASE}\nERROR: {OTHER}\n")
        self.assertEqual(status, 0, report)
        self.assertIn(f"make check: QUARANTINED (flaky): {COMMAND}: {CASE}, {OTHER}", report.splitlines())
        unlisted = "test_c (__main__.Example.test_c)"
        status, report = self.report(f"FAIL: {OTHER}\nERROR: {unlisted}\n")
        self.assertEqual(status, 1, report)
        self.assertNotIn("QUARANTINED", report)

    def test_a_repair_is_not_excused_by_its_own_entry_on_main(self):
        self.add_on_main_meanwhile("item/harness_repair-b", ENTRY + f"{COMMAND}\t{OTHER}\tharness/repair-b\n")
        status, report = self.report(f"FAIL: {OTHER}\n")
        self.assertEqual(status, 1, report)
        self.assertNotIn("QUARANTINED", report)

    def test_an_entry_the_repair_removed_does_not_come_back_from_main(self):
        self.add_on_main_meanwhile("item/harness_repair-a", ENTRY + f"{COMMAND}\t{OTHER}\tharness/repair-b\n")
        self.list.write_text("")
        status, report = self.report(f"FAIL: {CASE}\n")
        self.assertEqual(status, 1, report)
        self.assertNotIn("QUARANTINED", report)

    def test_a_broken_list_on_main_excuses_nothing_and_is_named(self):
        self.add_on_main_meanwhile("item/harness_other", ENTRY + f"{COMMAND}\t{OTHER}\n")
        status, report = self.report(f"FAIL: {OTHER}\n")
        self.assertEqual(status, 1, report)
        self.assertIn("make check: main's flaky tests were not read: ", report)

    def check_with_repeat(self, during_repeat, *cases, failing=()):
        """Runs the check where the suites fail `cases`, calling `during_repeat` while it repeats
        them with the build of a Work step. Returns the status, the report and the cases repeated."""
        repeated = []

        def run(wt, command):
            repeated.extend(command.split(" --only ")[1].split(","))
            during_repeat()
            return 1, ""

        sys.path.append(str(ROOT / "harness"))
        import build_kind
        said = "".join(f"check-suites: failed test case {case}\n" for case in cases)
        with patch.object(build_kind, "effective", lambda *args: (build_kind.WORK, None)), \
                patch.object(build_kind, "switch", lambda *args: None), \
                patch.object(subprocess, "run", self.stand_in_repeat(run)):
            status, report = self.report(said, command=self.suites())
        return status, report, sorted(repeated)

    def stand_in_repeat(self, run):
        """subprocess.run, but for the command that repeats cases."""
        real = subprocess.run

        def stand_in(args, **kwargs):
            if args[:1] == ["harness/limited"] and "tools/build --test --only " in args[-1]:
                status, output = run(kwargs["cwd"], args[-1])
                return subprocess.CompletedProcess(args, status, output)
            return real(args, **kwargs)

        return stand_in

    def list_on_main(self, *cases):
        entries = ENTRY + "".join(f"{self.suites()}\t{case}\tharness/repair-b\n" for case in cases)
        self.add_on_main_meanwhile("item/harness_other", entries)

    def run_record(self):
        path = self.root / ".build/check-run.json"
        return json.loads(path.read_text()) if path.exists() else None

    def test_a_listed_case_is_not_repeated(self):
        self.list_on_main("ExampleTests.testListed")
        status, report, repeated = self.check_with_repeat(
            lambda: None, "ExampleTests.testListed", "ExampleTests.testOwn")
        self.assertEqual((status, repeated), (1, ["ExampleTests/testOwn"]), report)

    def test_an_entry_that_comes_during_the_repeat_passes_the_check_and_is_named(self):
        self.git("switch", "-qc", "item/harness_other")

        def meanwhile():
            self.git("switch", "-q", "main")
            self.list.write_text(ENTRY + f"{self.suites()}\tExampleTests.testLate\tharness/repair-b\n")
            self.git("-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                     "commit", "-qm", "meanwhile", "--", "harness/flaky-tests.txt")
            self.git("switch", "-q", "item/harness_other")

        status, report, repeated = self.check_with_repeat(meanwhile, "ExampleTests.testLate")
        self.assertEqual((status, repeated, report.splitlines()[-1]), (0, ["ExampleTests/testLate"], "make check: ok"),
                         report)
        self.assertIn(f"make check: listed on main late in the check: {self.suites()}: ExampleTests.testLate",
                      report.splitlines())
        self.assertNotIn("FAILED", report)
        self.assertIsNone(self.run_record())

    def test_an_entry_read_in_time_is_not_called_late(self):
        self.list_on_main("ExampleTests.testListed")
        status, report, repeated = self.check_with_repeat(lambda: None, "ExampleTests.testListed")
        self.assertEqual((status, repeated), (0, []), report)
        self.assertNotIn("listed on main late", report)

    def test_the_record_and_report_of_a_check_let_a_landing_go_on_once_listed(self):
        self.git("switch", "-qc", "item/harness_other")
        status, report = self.report(f"FAIL: {OTHER}\n")
        self.assertEqual((status, self.run_record()), (1, {"version": 1, "failed": [COMMAND]}), report)
        sys.path.append(str(ROOT / "harness"))
        import flaky_tests
        import listed_check
        (self.root / "check.out").write_text(report)
        kept = self.root / "kept.json"
        self.assertTrue(listed_check.keep(kept, self.root, self.root / "check.out", "0" * 40, "0" * 40))
        record = listed_check.take(kept)
        for entries, refused in (({(COMMAND, OTHER, REPAIR)}, False), ({(COMMAND, CASE, REPAIR)}, True)):
            with self.subTest(refused=refused):
                why = listed_check.refusal(record, self.root / "check.out", "0" * 40, entries)
                self.assertEqual(why is not None, refused, why)

    def test_a_check_that_did_not_run_everything_leaves_no_record(self):
        (self.root / ".build").mkdir()
        (self.root / ".build/check-run.json").write_text("an earlier run's")
        status, report = self.report(f"FAIL: {OTHER}\n", command="tools/build --build-tests")
        self.assertEqual((status, self.run_record()), (1, None), report)

    def test_repair_item_can_remove_its_entry(self):
        self.git("switch", "-qc", "item/harness_repair-a")
        self.list.write_text("")
        ran = self.invoke("tools/check", "--validate-flaky-list")
        self.assertEqual((ran.returncode, ran.stdout, ran.stderr), (0, "", ""))


if __name__ == "__main__":
    unittest.main()
