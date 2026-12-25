# SPDX-License-Identifier: Apache-2.0
"""A unit test that starts a tool of its worktree which takes a lock `make check` holds (ADR-0345)."""
import os
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[2]


class WorktreeLockTests(unittest.TestCase):
    def test_starting_conform_of_the_worktree_fails_in_seconds(self):
        # Without the mark the command would run every probe: fail before starting it.
        self.assertIn(str(ROOT), os.environ.get("NASHI_TESTS_OF", "").split("\n"),
                      "the runner of these tests did not mark its processes (run_tests.py)")
        done = subprocess.run([sys.executable, "-B", str(ROOT / "tools/conform"), "--filter", "Foundation", "--no-write"],
                              cwd=ROOT, stdin=subprocess.DEVNULL, capture_output=True, text=True,
                              timeout=60)  # limit: the refusal must come in seconds, not after a wait
        self.assertEqual((done.returncode, done.stdout), (2, ""), done.stderr)
        self.assertIn("tools/conform: refused: this process runs under the tests of %s" % ROOT, done.stderr)
        self.assertIn("runner.lock", done.stderr)


if __name__ == "__main__":
    unittest.main()
