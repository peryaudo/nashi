# SPDX-License-Identifier: Apache-2.0
from contextlib import redirect_stdout
import io
import json
import os
from pathlib import Path
import runpy
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
CHECK = runpy.run_path(str(ROOT / "tools/check"))
from check_worker import UnknownCommand, validate
from flow_common import check_owner

TESTS = "python3 -B -m unittest discover -s fuzz/minimize/tests"
COMBINE = "tools/conform --fuzz Combine --check"
FOUNDATION = "tools/conform --fuzz Foundation --check"


class CheckOwners(unittest.TestCase):
    def test_api_docs_check_attributes_only_item_findings_to_a_failure(self):
        from check_details import details

        inherited = "api-docs-check: main: Foundation/Demo: Widget type entry has membersTranscribed false"
        failure = "api-docs-check: Foundation/Demo: Demo.init() has no compile probe"
        later = "api-docs-check: later than oracle: Foundation/Demo: Later [struct]: iOS 27.0 > 26.2"
        self.assertEqual(details("tools/api-docs-check --check", [inherited, later, failure], False), {failure})

    def test_every_command_run_by_full_check_has_an_owner(self):
        main = CHECK["main"]

        executed = []

        def step(command):
            executed.append(command)
            self.assertIsNotNone(check_owner(command), f"No landing owner for {command}")
            return command, 0, ""

        def git(*args, **options):
            return {"merge-base": "base\n", "diff": "Sources/Foundation/demo.swift\0",
                    "ls-files": "", "symbolic-ref": "item/Foundation_NSArray"}[args[0]]

        def check_open(path, mode="r"):
            if str(path).endswith("/.build/check-phases.json"):
                return io.StringIO()
            return open(path, mode)

        with patch.dict(main.__globals__, step=step, git=git, flaky_entries=lambda: {}, open=check_open), \
                patch.dict(os.environ, FULL="1"), redirect_stdout(io.StringIO()), patch("os.makedirs"):
            self.assertEqual(main(), 0)
        self.assertEqual(executed.count("tools/lint-integrity"), 1)

    def test_unit_tests_run_for_a_change_of_a_test_or_of_the_command_nashi(self):
        selected = CHECK["UNIT_PATHS"].match
        for path in ("Tests/NashiBuildTests/test_build.py", "Tests/NashiRuntimeTests/NashiBuildTests.swift", "nashi",
                     "Sources/nashi/main.swift"):
            self.assertTrue(selected(path), path)
        for path in ("docs/nashi", "nashi.md", "BACKLOG.md"):
            self.assertFalse(selected(path), path)

    def test_similarity_work_budget_runs_for_changes_to_either_tree_or_tools(self):
        command = "python3 harness/tests/test_thirdparty_similarity.py"
        select = CHECK["tool_tests"]
        for paths in (["Sources/Foundation/demo.swift"], ["ThirdParty/vendor/data.txt"],
                      ["tools/thirdparty-similarity"], ["Sources/demo.swift", "tools/check"]):
            with self.subTest(paths=paths):
                self.assertEqual(select(paths, False).count(command), 1)
        self.assertEqual(select(["docs/README.md"], False).count(command), 0)
        self.assertEqual(select([], True).count(command), 1)

    def test_app_tree_changes_run_the_live_oracle_judge(self):
        command = CHECK["APP_TREE_LIVE"]
        select = CHECK["tool_tests"]
        for path in ("harness/oracle-daemon", "harness/oracle-request", "oracle/OracleHost/app_tree.py",
                     "oracle/OracleHost/Sources/AppTree/Capture.swift", "conformance/ProbeKit/Sources/UIKitSnapshot.swift",
                     "Tests/NashiBuildTests/MinimalApp/Sources/MinimalApp/main.swift"):
            with self.subTest(path=path):
                self.assertEqual(select([path], False).count(command), 1)
        self.assertNotIn(command, select(["Sources/Foundation/demo.swift"], False))
        self.assertEqual(check_owner(command), "implementer")
        validate({command: []}, CHECK)

    def test_oracle_unavailable_has_a_separate_landing_result(self):
        command = CHECK["APP_TREE_LIVE"]
        main = CHECK["main"]
        for live_status, other_status, expected in ((6, 0, 6), (1, 0, 1), (6, 1, 1), (0, 0, 0)):
            with self.subTest(live_status=live_status, other_status=other_status), tempfile.TemporaryDirectory() as root:
                def git(*args, **options):
                    return {"merge-base": "base\n", "diff": "oracle/OracleHost/app_tree.py\0", "ls-files": ""}[args[0]]

                def phase(name, commands, phases):
                    return [(check, live_status if check == command else other_status if check == "tools/lint-integrity" else 0, "diagnostic")
                            for check in commands]

                output = io.StringIO()
                with patch.dict(main.__globals__, WT=root, git=git, phase=phase, flaky_entries=lambda: {},
                                HoldoutNames=lambda root: None, failed_output=lambda command, body, held: body), \
                        patch("os.listdir", return_value=[]), patch.dict(os.environ, {"FULL": ""}), redirect_stdout(output):
                    self.assertEqual(main(), expected)
                phases = json.loads((Path(root) / ".build/check-phases.json").read_text())
                self.assertEqual(phases.get("oracle_waiting"), True if expected == 6 else None)
                self.assertEqual("make check: FAILED (status 1): " + command in output.getvalue(), live_status == 1)
                self.assertNotIn("make check: FAILED (status 6)", output.getvalue())

    def test_coregraphics_change_checks_foundation_clients(self):
        modules = CHECK["affected_modules"]
        available = {"Combine", "CoreGraphics", "Foundation", "QuartzCore", "UIKit"}
        for path in ("Sources/CoreGraphics/Geometry.swift",
                     "ThirdParty/swift-corelibs-foundation/Sources/CoreGraphics/CGFloat.swift"):
            self.assertEqual(modules([path], available), ["CoreGraphics", "Foundation", "QuartzCore", "UIKit"])
            self.assertEqual(modules([path], {"Foundation"}), ["Foundation"])
        self.assertEqual(modules(["Sources/QuartzCore/Transform.swift"], available), ["QuartzCore", "UIKit"])
        self.assertEqual(modules(["Sources/Foundation/Date.swift"], available), ["Foundation", "UIKit"])
        self.assertEqual(modules(["Sources/Combine/Publisher.swift"], available), ["Combine"])

    def test_mode_check_requires_its_diagnostic(self):
        command = "tools/some-new-check"
        self.assertIsNone(check_owner(command))
        self.assertEqual(check_owner(command, f"lint: {command} has a shebang but is not executable"), "implementer")


class FuzzChecks(unittest.TestCase):
    def setUp(self):
        self.root = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.fuzz = self.root / "fuzz"
        (self.fuzz / "minimize" / "tests").mkdir(parents=True)
        (self.fuzz / "Combine").mkdir()

    def plan(self, *paths, full=False):
        return CHECK["fuzz_checks"](self.root, paths, full)

    def test_combine_change(self):
        self.assertEqual(self.plan("fuzz/Combine/Generator.swift"), [TESTS, COMBINE])

    def test_new_module_is_planned_even_without_check_script(self):
        (self.fuzz / "Foundation").mkdir()
        self.assertEqual(self.plan("fuzz/Foundation/Interpreter.swift"), [TESTS, COMBINE, FOUNDATION])

    def test_conform_change(self):
        self.assertEqual(self.plan("tools/conform"), [TESTS, COMBINE])

    def test_unrelated_change(self):
        self.assertEqual(self.plan("Sources/Combine/Publisher.swift", "tools/conform-notes"), [])

    def test_full_check(self):
        self.assertEqual(self.plan(full=True), [TESTS, COMBINE])

    def test_listing_distinguishes_directories_from_files_and_preserves_case(self):
        (self.fuzz / "combine").mkdir()
        (self.fuzz / ".cache").mkdir()
        (self.fuzz / "README.md").touch()
        self.assertEqual(self.plan("tools/conform"), [TESTS, COMBINE, "tools/conform --fuzz combine --check"])

    def test_invalid_entries_fail_planning(self):
        for name, create in (
            ("Alias", lambda path: path.symlink_to(self.fuzz / "Combine")),
            ("Pipe", os.mkfifo),
            ("README.md", Path.mkdir),
        ):
            with self.subTest(name=name), tempfile.TemporaryDirectory() as root:
                directory = Path(root) / "fuzz"
                directory.mkdir()
                create(directory / name)
                with self.assertRaisesRegex(ValueError, f"invalid fuzzer directory {name!r}"):
                    CHECK["fuzz_checks"](root, ["tools/conform"], False)

    def test_failure_replay_accepts_only_command_shape(self):
        validate({TESTS: [], COMBINE: [], CHECK["flaky_tests"].VALIDATE: []}, CHECK)
        with self.assertRaises(UnknownCommand):
            validate({COMBINE + " && false": []}, CHECK)

    def test_failed_fuzzer_fails_check_and_names_module(self):
        def git(*args, **options):
            return {"merge-base": "base\n", "diff": "fuzz/Combine/Generator.swift\0", "ls-files": ""}[args[0]]

        def phase(name, commands, phases):
            return [(command, int(command == COMBINE), "") for command in commands]

        main = CHECK["main"]
        output = io.StringIO()
        with patch.dict(main.__globals__, WT=self.root, git=git, phase=phase, flaky_entries=lambda: {},
                        HoldoutNames=lambda root: None, failed_output=lambda command, body, held: body), \
             patch("os.listdir", return_value=[]), patch.dict("os.environ", {"FULL": ""}), redirect_stdout(output):
            self.assertEqual(main(), 1)
        self.assertIn("make check: FAILED (status 1): tools/conform --fuzz Combine --check", output.getvalue().splitlines())


if __name__ == "__main__":
    unittest.main()
