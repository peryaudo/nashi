# SPDX-License-Identifier: Apache-2.0
"""The thumb and sparkle symbols in the picture of a session."""
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import time
import unittest

from test_build import png_pixels

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 300
NAMES = ["sparkle", "arrow.clockwise.circle.fill", "text.justify.left", "hand.thumbsup.fill",
         "hand.thumbsdown.fill"]
PLACES = ["alone", "label", "button", "small", "large"]


class ThumbAndSparklePictureTests(unittest.TestCase):
    def test_the_five_symbols_show_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-thumb-sparkle-") as scratch:
            executable = Path(scratch) / "thumb-sparkle"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIThumbAndSparklePicture.swift"),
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

            command("install", "thumb-sparkle", executable)
            identifier = command("run", "thumb-sparkle").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)

            count = len(NAMES) * len(PLACES)
            deadline = time.monotonic() + HANG_LIMIT
            while len(lines := [line.split() for line in (session / "output.log").read_text().splitlines()
                                if line.startswith("frame ")]) < count:
                self.assertLess(time.monotonic(), deadline, lines)
                time.sleep(0.05)
            frames = {line[1]: [float(value) for value in line[2:]] for line in lines}
            self.assertEqual(sorted(frames), sorted(f"{place}.{name}" for place in PLACES for name in NAMES))
            image = Path(scratch) / "picture.png"
            command("screenshot", "-o", str(image), "--session", session.name)
            pixel = png_pixels(image.read_bytes())

            def shown(key):
                """The pixels of a frame that are not the white of the screen, from the frame's corner."""
                x, y, width, height = frames[key]
                left, top = round(x * 3), round(y * 3)
                return {(column - left, row - top)
                        for row in range(top, round((y + height) * 3))
                        for column in range(left, round((x + width) * 3))
                        if sum(pixel(column, row)[:3]) < 600}

            def extent(pixels):
                columns, rows = [column for column, _ in pixels], [row for _, row in pixels]
                return max(columns) - min(columns) + 1, max(rows) - min(rows) + 1

            for place in PLACES:
                masks = [shown(f"{place}.{name}") for name in NAMES]
                for name, mask in zip(NAMES, masks):
                    self.assertGreater(len(mask), 100, (place, name))
                # Each name draws its own icon.
                for index, mask in enumerate(masks):
                    for other in range(index):
                        self.assertNotEqual(mask, masks[other], (place, NAMES[index], NAMES[other]))
            for name in NAMES:
                small, large = extent(shown(f"small.{name}")), extent(shown(f"large.{name}"))
                # 40 points against 12.
                self.assertGreater(large[0], 2.5 * small[0], name)
                self.assertGreater(large[1], 2.5 * small[1], name)
                self.assertLess(large[0], 4 * small[0], name)
                self.assertLess(large[1], 4 * small[1], name)


if __name__ == "__main__":
    unittest.main()
