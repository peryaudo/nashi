# SPDX-License-Identifier: Apache-2.0
"""A session's picture of a continuous rounded rectangle whose radius is half its side is a circle
(docs/spec/SwiftUI/ShapeKinds.md)."""
import json
import math
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT, png_pixels
from test_canvas import DESCRIPTION, REPOSITORY

# A shape of 220 by 220 points, centered on a white screen.
SOURCE = '''import SwiftUI

@main
struct SampleApp: App {
    var body: some Scene {
        WindowGroup {
            ZStack {
                Color.white
                RoundedRectangle(cornerRadius: 110).fill(Color(red: 0, green: 0, blue: 0)).frame(width: 220, height: 220)
            }
            .ignoresSafeArea()
        }
    }
}
'''


class RoundCornerPictureTests(unittest.TestCase):
    def test_a_corner_of_half_the_side_is_drawn_as_a_circle(self):
        with tempfile.TemporaryDirectory(prefix="nashi-round-corner-") as scratch:
            package = Path(scratch) / "app"
            for path, text in (("project.yml", DESCRIPTION), ("Sources/App.swift", SOURCE)):
                (package / path).parent.mkdir(parents=True, exist_ok=True)
                (package / path).write_text(text)

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            command("build")
            session = command("run")["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                picture = Path(scratch) / "picture.png"
                command("screenshot", "-o", picture)
            finally:
                os.kill(pid, signal.SIGTERM)
            data = picture.read_bytes()
            pixel = png_pixels(data)
            width, height = (int.from_bytes(data[at:at + 4], "big") for at in (16, 20))

            def covered(x, y):
                return 1 - pixel(x, y)[0] / 255

            # The pixels of the shape: three to a point.
            side, radius = 660, 330
            # The system's marks lie above and below the shape's own run of ink in the middle column.
            top = bottom = height // 2
            while top > 0 and covered(width // 2, top - 1) > 0.5:
                top -= 1
            while bottom < height and covered(width // 2, bottom) > 0.5:
                bottom += 1
            left = (width - side) // 2
            self.assertEqual(bottom - top, side)
            # Down to the diagonal and beyond, a row's ink left of the middle reaches the circle.
            for y in range(2, radius):
                reached = sum(covered(x, top + y) for x in range(left - 3, left + radius))
                expected = math.sqrt(radius ** 2 - (radius - y - 0.5) ** 2)
                with self.subTest(row=y):
                    self.assertAlmostEqual(reached, expected, delta=0.6)
