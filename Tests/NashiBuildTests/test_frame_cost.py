# SPDX-License-Identifier: Apache-2.0
"""A screen full of drawing: its picture as it was, and the processor time of one frame of it
(docs/spec/SwiftUI/Canvas.md, "Speed")."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import signal
import struct
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT, png_pixels
from test_canvas import DESCRIPTION
from test_live_session import Client


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
# Seconds of processor time for one frame of a live client, without a PNG.
# One and a half times the 350 to 375 ms reached: docs/spec/SwiftUI/Canvas.md, "Speed".
FRAME_BOUND = 0.55
FRAMES = 10


def pixels(data, size):
    """The red, green and blue of every pixel of a screenshot, row by row."""
    picture = png_pixels(data)
    return b"".join(bytes(picture(x, y)) for y in range(size[1]) for x in range(size[0]))


def as_it_was(found, recorded):
    """The picture of before, if `found` differs from it only as recorded: by one level, at these bytes."""
    before = bytearray(found)
    for gaps, difference in ((recorded["one_above"], 1), (recorded["one_below"], -1)):
        offset = 0
        for gap in gaps:
            offset += gap
            before[offset] -= difference
    return bytes(before)


class FrameCostTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-frame-")
        cls.addClassCleanup(scratch.cleanup)
        cls.package = Path(scratch.name) / "app"
        (cls.package / "Sources").mkdir(parents=True)
        (cls.package / "project.yml").write_text(DESCRIPTION)
        shutil.copy(HERE / "SwiftUIFrameCost.swift", cls.package / "Sources/App.swift")
        cls.command("build")

    @classmethod
    def command(cls, *arguments):
        result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=cls.package,
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        if result.returncode != 0:
            raise AssertionError(result.stderr)
        return json.loads(result.stdout)

    def run_app(self, *arguments):
        session = self.package / ".nashi/sessions" / self.command(
            "run", *(word for argument in arguments for word in ("--arg", argument)))["session"]
        pid = int((session / "pid").read_text())
        self.addCleanup(os.kill, pid, signal.SIGKILL)
        return session, pid

    def test_no_sample_of_the_screen_or_of_any_kind_of_drawing_has_changed(self):
        # The fixture holds no picture: a digest of the one drawn before the canvas was made faster, and
        # every byte that has differed from it since, each by one level. A digest that does not come out
        # means that some sample is now elsewhere.
        recorded = json.loads((HERE / "fixtures/frame_cost_pictures.json").read_text())
        for name, taken in recorded.items():
            with self.subTest(picture=name):
                self.run_app(*taken["arguments"])
                path = self.package.parent / f"{name}.png"
                self.command("screenshot", "-o", path)
                data = path.read_bytes()
                self.assertEqual(list(struct.unpack(">II", data[16:24])), taken["size"])
                before = as_it_was(pixels(data, taken["size"]), taken)
                self.assertEqual(hashlib.sha256(before).hexdigest(), taken["sha256_of_rgb_before"])

    def test_a_pixel_whose_center_lies_on_a_hard_stop_takes_the_color_after_it(self):
        self.run_app("stops")
        path = self.package.parent / "stops.png"
        self.command("screenshot", "-o", path)
        pixel = png_pixels(path.read_bytes())
        for index, (left, width) in enumerate(((0, 15), (0, 201), (1, 13), (2, 101), (1, 301))):
            middle, row = 3 * left + (3 * width - 1) // 2, 3 * (110 + 30 * index)
            with self.subTest(left=left, width=width):
                self.assertEqual([tuple(pixel(x, row)[:3]) for x in (middle - 1, middle, middle + 1)],
                                 [(255, 0, 0), (0, 0, 255), (0, 0, 255)])

    def test_one_frame_of_a_live_client_takes_little_processor_time(self):
        kind = REPOSITORY / ".build/nashi-target/kind"
        if kind.exists() and kind.read_text().strip() == "work":
            self.skipTest("the bound holds for the full build, which the landing tests (harness/build-kinds.md)")
        session, pid = self.run_app()
        self.command("clock", "mode", "manual")
        # The button, which starts the timeline and the bobbing.
        self.command("tap", "201,815")
        client = Client(session)
        self.addCleanup(client.close)
        client.receive()

        def processor_time():
            fields = Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()
            return (int(fields[11]) + int(fields[12])) / os.sysconf("SC_CLK_TCK")

        def frame():
            # One step of 1/60 s paints the canvas once; the client asks after it, so one picture follows.
            self.command("clock", "advance", "0.016666667")
            client.ready()
            return client.receive()[5]

        # The first frames read what later ones keep: the icons, a shadow that stays.
        previous = [frame() for _ in range(2)][-1]
        before = processor_time()
        for _ in range(FRAMES):
            picture = frame()
            self.assertNotEqual(picture, previous, "the screen did not move, so no frame was made")
            previous = picture
        taken = (processor_time() - before) / FRAMES
        print(f"frame cost: {taken * 1000:.0f} ms of processor time")
        self.assertLess(taken, FRAME_BOUND)


if __name__ == "__main__":
    unittest.main()
