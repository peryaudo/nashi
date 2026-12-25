# SPDX-License-Identifier: Apache-2.0
"""The parts the lazy grids draw, at their places in a session's picture."""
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

# The scroll views stand under the 62 points of the status bar: a vertical grid of two 60 point
# columns in 300 by 160 points, and under it a horizontal grid of two 40 point rows in 300 by 200.
FRAMES = {
    "VHeader": (0, 62, 300, 24), "VRed": (86, 92, 60, 30), "VGreen": (154, 92, 60, 30),
    "VText": (86, 128, 60, 30), "VFooter": (0, 164, 300, 16),
    "HHeader": (0, 222, 24, 200), "HRed": (30, 278, 50, 40), "HGreen": (30, 326, 50, 40),
    "HText": (86, 278, 50, 40), "HFooter": (142, 222, 16, 200),
}
COLORS = {"VRed": (255, 0, 0), "VGreen": (0, 255, 0), "VHeader": (0, 0, 255), "VFooter": (255, 255, 0),
          "HRed": (255, 0, 0), "HGreen": (0, 255, 0), "HHeader": (0, 0, 255), "HFooter": (255, 255, 0)}


def close(color, expected, tolerance=3):
    return all(abs(a - b) <= tolerance for a, b in zip(color, expected))


class LazyGridPictureTests(unittest.TestCase):
    def test_swiftui_lazy_grid_content_follows_a_change_of_width(self):
        with tempfile.TemporaryDirectory(prefix="nashi-lazy-grid-resize-") as scratch:
            executable = Path(scratch) / "lazy-grid-resize"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUILazyGridResize.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            run = subprocess.run([executable], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_lazy_grids_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-lazy-grid-picture-") as scratch:
            executable = Path(scratch) / "lazy-grid-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUILazyGridPicture.swift"),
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

            command("install", "lazy-grid-picture", executable)
            identifier = command("run", "lazy-grid-picture").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)

            deadline = time.monotonic() + HANG_LIMIT
            while True:
                lines = [line.split() for line in (session / "output.log").read_text().splitlines()
                         if line.startswith("frame ")]
                frames = {line[1]: tuple(float(value) for value in line[2:]) for line in lines}
                if len(frames) == len(FRAMES):
                    break
                self.assertLess(time.monotonic(), deadline, frames)
                time.sleep(0.05)
            self.assertEqual(frames, FRAMES)
            client = Client(session)
            self.addCleanup(client.close)
            client.settle()

            # Just inside the two far corners of each part of one color, and just outside them.
            for name, color in COLORS.items():
                x, y, width, height = FRAMES[name]
                for point in ((x + 1.5, y + 1.5), (x + width - 1.5, y + height - 1.5)):
                    self.assertTrue(close(client.pixel(*point)[:3], color), (name, point, client.pixel(*point)))
                beside = (x + width + 1.5, y + height + 1.5)
                self.assertFalse(close(client.pixel(*beside)[:3], color), (name, beside))

            def dark(name):
                x, y, width, height = FRAMES[name]
                return sum(close(client.pixel(column + 0.5, row + 0.5)[:3], (0, 0, 0), 60)
                           for row in range(y, y + height) for column in range(x, x + width))

            # The texts of the cells and of the header are drawn in their frames.
            for name in ("VText", "HText"):
                self.assertGreater(dark(name), 8, name)
            x, y, width, height = FRAMES["VHeader"]
            ink = sum(close(client.pixel(column + 0.5, row + 0.5)[:3], (0, 0, 0), 60)
                      for row in range(y, y + height) for column in range(x + 120, x + 180))
            self.assertGreater(ink, 8)


if __name__ == "__main__":
    unittest.main()
