#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""tools/check runs a new harness/tests/test_*.py without an entry in its lists (found_tests), run by
`make check` (tools/check)."""
import ast
import os
from pathlib import Path
import runpy
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
CHECK = runpy.run_path(str(ROOT / "tools/check"))
from check_worker import validate
from flow_common import check_owner

found_tests = CHECK["found_tests"]


class FoundTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.tests = self.root / "harness/tests"
        self.tests.mkdir(parents=True)

    def put(self, name):
        (self.tests / name).write_text("")

    def test_a_new_file_is_run_and_a_named_one_or_a_helper_is_not_run_twice(self):
        for name in ("test_new.py", "test_other.py", "test_named.py", "test_classes.py", "helper.py",
                     "test_data.json", ".test_hidden.py"):
            self.put(name)
        named = ["python3 harness/tests/test_named.py", "python3 harness/tests/test_classes.py OneTests"]
        self.assertEqual(found_tests(str(self.root), named),
                         ["python3 -B harness/tests/test_new.py", "python3 -B harness/tests/test_other.py"])

    def test_a_copy_without_the_directory_finds_none(self):
        self.assertEqual(found_tests(str(self.root / "elsewhere"), []), [])

    def test_an_odd_entry_of_a_test_name_stops_the_check(self):
        self.put("real")
        makers = {
            "test_link.py": lambda path: path.symlink_to(self.tests / "real"),
            "test_dangling.py": lambda path: path.symlink_to(self.tests / "none"),
            "test_fifo.py": os.mkfifo,
            "test_directory.py": Path.mkdir,
            "Test_case.py": Path.touch,
            "test_suffix.PY": Path.touch,
            "test_a-b.py": Path.touch,
        }
        for name, make in makers.items():
            with self.subTest(name=name):
                make(self.tests / name)
                with self.assertRaisesRegex(ValueError, f"harness/tests/{name} must be a regular file"):
                    found_tests(str(self.root), [])
                (self.tests / name).rmdir() if name == "test_directory.py" else (self.tests / name).unlink()

    def test_a_directory_that_is_a_link_or_a_file_stops_the_check(self):
        for name, make in (("link", lambda path: path.symlink_to(self.tests)), ("file", Path.touch)):
            with self.subTest(name=name):
                (self.root / name / "harness").mkdir(parents=True)
                make(self.root / name / "harness/tests")
                with self.assertRaisesRegex(ValueError, "harness/tests must be a real directory"):
                    found_tests(str(self.root / name), [])

    def test_every_file_of_the_repository_is_run_and_has_an_owner(self):
        commands = CHECK["TOOL_TESTS"]
        run = {word for command in commands for word in command.split()}
        files = sorted(path.name for path in (ROOT / "harness/tests").glob("test_*.py"))
        self.assertIn("test_found_tests.py", files)
        self.assertEqual([name for name in files if f"harness/tests/{name}" not in run], [])
        mine = "python3 -B harness/tests/test_found_tests.py"
        self.assertEqual(commands.count(mine), 1)
        self.assertEqual(CHECK["tool_tests"](["harness/tests/test_found_tests.py"], False).count(mine), 1)
        self.assertEqual(check_owner(mine), "implementer")
        validate({mine: []}, CHECK)

    def test_every_file_of_the_repository_runs_its_tests_when_started(self):
        # A file that tools/check starts and that calls no main() would pass without running a test.
        for path in sorted((ROOT / "harness/tests").glob("test_*.py")):
            guards = [node for node in ast.parse(path.read_bytes()).body
                      if isinstance(node, ast.If) and "__name__" in ast.dump(node.test)]
            calls = [call.func for guard in guards for call in ast.walk(guard) if isinstance(call, ast.Call)]
            with self.subTest(path=path.name):
                self.assertTrue(any(isinstance(func, ast.Attribute) and func.attr == "main" for func in calls))


if __name__ == "__main__":
    unittest.main()
