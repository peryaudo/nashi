# SPDX-License-Identifier: Apache-2.0
"""The platters of buttons without a font at their control sizes, in a session's picture."""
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

ACCENT = (0, 136, 255)
# The title of each button, the padding of its platter at each side and above and below, and its height.
BUTTONS = [("Mini", 10, 5, 28), ("Small", 10, 5, 28), ("Large", 20, 15, 50 + 1 / 3)]


class ControlSizePictureTests(unittest.TestCase):
    def test_platters_of_mini_small_and_large_buttons_in_the_picture(self):
        with tempfile.TemporaryDirectory(prefix="nashi-control-size-picture-") as scratch:
            executable = Path(scratch) / "control-size-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIControlSizePicture.swift"),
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

            command("install", "control-size-picture", executable)
            identifier = command("run", "control-size-picture").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)

            deadline = time.monotonic() + HANG_LIMIT
            while len(lines := [line.split() for line in (session / "output.log").read_text().splitlines()
                                if line.startswith("frame ")]) < 2 * len(BUTTONS):
                self.assertLess(time.monotonic(), deadline, lines)
                time.sleep(0.05)
            frames = {line[1]: [float(value) for value in line[2:]] for line in lines}
            client = Client(session)
            self.addCleanup(client.close)
            client.settle()

            def accent(x, y):
                return all(abs(a - b) <= 3 for a, b in zip(client.pixel(x, y)[:3], ACCENT))

            for title, horizontal, vertical, height in BUTTONS:
                x, y, width, frame_height = frames[title]
                _, _, text_width, text_height = frames[title + "Text"]
                self.assertAlmostEqual(frame_height, height, delta=0.01, msg=title)
                self.assertAlmostEqual(frame_height, text_height + 2 * vertical, delta=0.01, msg=title)
                self.assertAlmostEqual(width, text_width + 2 * horizontal, delta=0.01, msg=title)
                # The platter in the picture, from end to end of its middle column and row.
                column = [row for row in range(int(y) - 8, int(y + frame_height) + 8)
                          if accent(x + width / 2, row + 0.5)]
                row = [column_ for column_ in range(int(x) - 8, int(x + width) + 8)
                       if accent(column_ + 0.5, y + frame_height / 2)]
                self.assertAlmostEqual(column[-1] + 1 - column[0], height, delta=2, msg=title)
                self.assertAlmostEqual(row[-1] + 1 - row[0], width, delta=2, msg=title)


if __name__ == "__main__":
    unittest.main()
