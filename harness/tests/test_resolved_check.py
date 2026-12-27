#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Selection and reader checks for landing after a test or gaps conflict."""
import contextlib
import io
import json
import os
from pathlib import Path
import runpy
import subprocess
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
CHECK = runpy.run_path(str(ROOT / "tools/check"))
from hang_limit import HANG_LIMIT
from record_files import keeps_after_conflict, resolution_readers


class ResolvedCheckTests(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name)
        self.scope = CHECK["resolved_only"].__globals__

    def write(self, path, text=""):
        file = self.root / path
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(text)
        return file

    def git(self, *args):
        subprocess.run(["git", "-C", self.root, *args], check=True, capture_output=True, timeout=HANG_LIMIT)

    def test_python_self_test_and_swift_each_run_whole(self):
        paths = ["Tests/NashiBuildTests/test_demo.py", "harness/tests/test_demo.py",
                 "Sources/Demo/Tests/Demo.swift"]
        for path in paths:
            self.write(path)
        with patch.dict(self.scope, WT=str(self.root),
                        suites_in_files=lambda files: ["FirstSuite", "SecondSuite"] if files == paths[2:] else []):
            self.assertEqual(CHECK["tests_for_resolution"](paths), [
                "python3 -B Tests/NashiBuildTests/run_tests.py --module test_demo",
                "python3 -B harness/tests/test_demo.py",
                "tools/build --test --only FirstSuite,SecondSuite",
            ])

    def test_fixture_and_swift_helper_run_all_unit_tests_and_self_tests(self):
        paths = [
            "Sources/Demo/Tests/Programs/run.swift",
            "Tests/DemoTests/helper.swift",
            "harness/tests/thirdparty_similarity/OwnWay.swift",
            "Tests/XcodeGenRecordingApp/src/Sources/main.swift",
            "Tests/XcodeGenRecordingApp/recorded-trees.json",
        ]
        for path in paths:
            self.write(path)
        with patch.dict(self.scope, WT=str(self.root), suites_in_files=lambda _: []):
            for path in paths:
                with self.subTest(path=path):
                    self.assertEqual(CHECK["tests_for_resolution"]([path]),
                                     [CHECK["SUITES"], *CHECK["TOOL_TESTS"]])

    def test_live_judges_and_shared_helpers_require_the_full_check(self):
        launch = CHECK["APP_LAUNCH_LIVE"]
        tree = CHECK["APP_TREE_LIVE"]
        scenario = CHECK["APP_SCENARIO_LIVE"]
        cases = {
            "harness/tests/test_oracle_app_launch.py": {launch},
            "harness/tests/test_oracle_app_tree.py": {launch, tree, scenario},
            "harness/tests/test_oracle_app_scenario.py": {scenario},
            "harness/tests/minimal_scenario.py": {launch, scenario},
        }
        for path, expected in cases.items():
            with self.subTest(path=path):
                self.assertFalse(keeps_after_conflict(path))
                actual = set(CHECK["tool_tests"]([path], False))
                self.assertEqual(actual & {launch, tree, scenario}, expected)

    def test_nested_package_test_wiring_and_product_reader(self):
        path = "Sources/UIKit/SystemIcons/Tests/SystemIconsTests.swift"
        self.git("init", "-qb", "main")
        self.write("Package.swift", '.testTarget(name: "SystemIconsTests", path: "Sources/UIKit/SystemIcons/Tests")\n')
        self.write(path, 'let fixture = "Sources/UIKit/SystemIcons/Tests/SystemIconsTests.swift"\n')
        self.git("add", "--", "Package.swift", path)
        self.assertTrue(keeps_after_conflict(path))
        self.assertFalse(keeps_after_conflict("Sources/UIKit/SystemIcons/Tests.swift"))
        self.assertEqual(list(resolution_readers(str(self.root), [path])), [])

        reader = "Sources/UIKit/SystemIcons/Reader.swift"
        self.write(reader, f'let fixture = "{path}"\n')
        self.git("add", "--", reader)
        self.assertEqual(list(resolution_readers(str(self.root), [path])), [f"{reader}:1: names {path}"])

    def test_judges_and_product_builds_disqualify_a_fixture_by_name_or_link(self):
        path = "Tests/DemoTests/Fixtures/sample.json"
        self.git("init", "-qb", "main")
        fixture = self.write(path)
        reader = "Sources/Demo/read.swift"
        probe = "conformance/probes/Demo/Read/probe.swift"
        judge = "harness/my-judge.py"
        link = "Sources/Demo/data.json"
        self.write(reader, f'// {path}\nlet path = "{path}"\n')
        self.write(probe, f'let path = "{path}"\n')
        self.write(judge, 'p = root / "Tests" / "DemoTests" / "Fixtures" / "sample.json"\n')
        (self.root / link).symlink_to(fixture)
        self.git("add", "--", path, reader, probe, judge, link)
        self.assertCountEqual(resolution_readers(str(self.root), [path]), [
            f"{reader}:2: names {path}", f"{probe}:1: names {path}", f"{judge}:1: names {path}",
            f"{link}: links to {path}",
        ])

    def test_a_reader_disqualifies_the_reduced_check_before_building(self):
        path = "Tests/DemoTests/Fixtures/sample.json"
        reader = "Sources/Demo/read.swift"
        self.git("init", "-qb", "main")
        self.write(path)
        self.write(reader, f'let path = "{path}"\n')
        self.git("add", "--", path, reader)
        said = io.StringIO()

        def phase(*args):
            self.fail(f"started a reduced check phase: {args[0]}")

        with patch.dict(self.scope, WT=str(self.root), phase=phase):
            with patch.dict(os.environ, NASHI_RESOLVED_PATHS=json.dumps([path]), NASHI_RESOLVED_ITEM="Demo/Area"):
                with contextlib.redirect_stderr(said):
                    self.assertEqual(CHECK["resolved_only"]([], False), 1)
        self.assertIn(f"{reader}:1: names {path}", said.getvalue())

    def test_recheck_runs_lints_then_build_tests_and_all_item_gap_areas(self):
        recorded = []
        path = "docs/known-gaps/Other/Area.md"
        changed = ["conformance/probes/Demo/Second/probe.swift"]
        self.git("init", "-qb", "main")
        self.write(path)
        self.git("add", "--", path)

        def phase(name, commands, *args):
            recorded.append((name, list(commands)))
            return [(command, 0, "") for command in commands]

        def overfit(area):
            recorded.append(("overfit", area))
            return area, 0, ""

        with patch.dict(self.scope, WT=str(self.root), phase=phase, script_lints=lambda: [],
                        judge_gap_area=overfit, write_phases=lambda _: None):
            with patch.dict(os.environ, NASHI_RESOLVED_PATHS=json.dumps([path]), NASHI_RESOLVED_ITEM="Demo/First"):
                with contextlib.redirect_stdout(io.StringIO()):
                    self.assertEqual(CHECK["resolved_only"](changed, False), 0)
        self.assertEqual(recorded, [
            ("lint", CHECK["LINT"]), ("build", [CHECK["BUILD"]]), ("unit", []),
            ("overfit", "Demo/First"), ("overfit", "Demo/Second"), ("overfit", "Other/Area"),
        ])


if __name__ == "__main__":
    unittest.main()
