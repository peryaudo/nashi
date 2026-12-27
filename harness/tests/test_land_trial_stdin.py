#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""A bounded landing command keeps its input across a timed-out poll."""

from pathlib import Path
import subprocess
import sys
import unittest
from unittest import mock

sys.path.append(str(Path(__file__).resolve().parents[1]))
from hang_limit import HANG_LIMIT
import land_trial


class TrialStdinTests(unittest.TestCase):
    def test_a_timed_out_poll_before_stdin_is_read_preserves_the_input(self):
        command = [sys.executable, "-c", """
import select
import sys
import time

time.sleep(0.5)
if not select.select([0], [], [], 2)[0]:  # limit: report missing input promptly on regression
    sys.exit("stdin did not become readable")
sys.stdout.buffer.write(sys.stdin.buffer.read())
"""]
        data = b"index entry\0" * 8192
        expired = []
        original = subprocess.Popen.communicate

        def communicate(process, *args, timeout):
            if not expired:
                # Simulate the parent missing its first poll before it can make any I/O progress.
                try:
                    return original(process, *args, timeout=0)  # limit: force expiry before the first write
                except subprocess.TimeoutExpired:
                    expired.append(True)
                    raise
            return original(process, *args, timeout=timeout)

        with mock.patch.object(subprocess.Popen, "communicate", communicate):
            result = land_trial.bounded_command(command, budget=land_trial.Budget(HANG_LIMIT, HANG_LIMIT),
                                                data=data)
        self.assertTrue(expired)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, data)


if __name__ == "__main__":
    unittest.main()
