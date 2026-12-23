#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""./dev starts nothing unless a human runs it, without arguments, in the root checkout."""
from pathlib import Path
import os
import pty
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
from hang_limit import HANG_LIMIT

DEV = ROOT / "dev"


class DevGuards(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp(prefix="nashi-dev-test-"))
        self.addCleanup(shutil.rmtree, self.root)
        shutil.copy(DEV, self.root / "dev")
        # Setup is the first thing ./dev runs. This one leaves a mark and ends the script.
        (self.root / "Makefile").write_text("setup:\n\ttouch started\n\tfalse\n")

    def run_dev(self, *args, terminal=True):
        master, slave = pty.openpty()
        try:
            stream = slave if terminal else subprocess.DEVNULL
            done = subprocess.run(["bash", self.root / "dev", *args], cwd=self.root, stdin=stream, stdout=slave,
                                  stderr=subprocess.PIPE, text=True, timeout=HANG_LIMIT)
            os.set_blocking(master, False)
            try:
                output = os.read(master, 65536).decode()
            except BlockingIOError:
                output = ""
        finally:
            os.close(master)
            os.close(slave)
        return done.returncode, output, done.stderr, (self.root / "started").exists()

    def test_the_root_checkout_and_a_terminal_reach_the_setup(self):
        (self.root / ".git").mkdir()
        self.assertTrue(self.run_dev()[3])

    def test_help_prints_the_usage_and_starts_nothing(self):
        (self.root / ".git").mkdir()
        for flag in ("--help", "-h"):
            status, output, _, started = self.run_dev(flag, terminal=False)
            self.assertEqual((status, started), (0, False))
            self.assertIn("usage: ./dev", output)

    def test_an_argument_is_refused(self):
        (self.root / ".git").mkdir()
        for args in (["status"], ["--help", "x"], [""]):
            status, _, errors, started = self.run_dev(*args)
            self.assertEqual((status, started), (2, False), args)
            self.assertIn("usage: ./dev", errors)

    def test_a_worktree_is_refused(self):
        (self.root / ".git").write_text("gitdir: elsewhere\n")
        status, _, errors, started = self.run_dev()
        self.assertEqual((status, started), (2, False))
        self.assertIn("not the root checkout", errors)

    def test_a_missing_terminal_is_refused(self):
        (self.root / ".git").mkdir()
        status, _, errors, started = self.run_dev(terminal=False)
        self.assertEqual((status, started), (2, False))
        self.assertIn("needs a terminal", errors)


if __name__ == "__main__":
    unittest.main()
