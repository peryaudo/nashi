# SPDX-License-Identifier: Apache-2.0
"""Spinners at their control sizes, in a session's picture."""
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import time
import unittest

from test_live_session import Client

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 300

SIDES = {"mini": 14, "small": 14, "regular": 20, "large": 37, "extraLarge": 37, "beside": 14, "grouped": 37}


class SpinnerPictureTests(unittest.TestCase):
    def test_a_spinner_of_each_size_in_the_picture(self):
        with tempfile.TemporaryDirectory(prefix="nashi-spinner-picture-") as scratch:
            executable = Path(scratch) / "spinner-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUISpinnerPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "spinner-picture", executable)
            identifier = command("run", "spinner-picture").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)

            deadline = time.monotonic() + HANG_LIMIT
            while len(lines := [line.split() for line in (session / "output.log").read_text().splitlines()
                                if line.startswith("frame ")]) < len(SIDES) + 1:
                self.assertLess(time.monotonic(), deadline, lines)
                time.sleep(0.05)
            frames = {line[1]: [float(value) for value in line[2:]] for line in lines}
            client = Client(session)
            self.addCleanup(client.close)
            client.settle()

            def inked(x, y):
                return min(client.pixel(x, y)[:3]) < 245

            for name, side in SIDES.items():
                x, y, width, height = frames[name]
                self.assertEqual((width, height), (side, side), name)
                # The top, bottom, leading and trailing spokes, on the middle column and row.
                column = [row for row in range(int(y) - 2, int(y + side) + 2) if inked(x + side / 2, row + 0.5)]
                row = [column_ for column_ in range(int(x) - 2, int(x + side) + 2)
                       if inked(column_ + 0.5, y + side / 2)]
                for found in (column, row):
                    self.assertTrue(found, name)
                    self.assertAlmostEqual(found[-1] + 1 - found[0], 0.93 * side, delta=2, msg=name)
                self.assertFalse(inked(x + side / 2, y + side / 2), name)

            beside, text = frames["beside"], frames["text"]
            self.assertAlmostEqual(text[0] - (beside[0] + beside[2]), 8, delta=0.5)


if __name__ == "__main__":
    unittest.main()
