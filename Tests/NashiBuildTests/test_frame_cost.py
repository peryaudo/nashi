# SPDX-License-Identifier: Apache-2.0
"""A screen full of drawing: its picture as it was, and the processor time of one frame of it
(docs/spec/SwiftUI/Canvas.md, "Speed")."""
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT, png_pixels
from test_canvas import DESCRIPTION
from test_live_session import Client


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
# Seconds of processor time for one frame of a live client, without a PNG.
# One and a half times the 384 ms reached: docs/spec/SwiftUI/Canvas.md, "Speed".
FRAME_BOUND = 0.58
FRAMES = 10


def samples(picture, taken):
    """The recorded points of a picture, row by row, as the fixture states them."""
    (left, top), bottom, (across, down) = taken["from"], taken["to"], taken["step"]
    return [[picture(x, y) for x in range(left, taken["size"][0], across)] for y in range(top, bottom, down)]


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
        recorded = json.loads((HERE / "fixtures/frame_cost_samples.json").read_text())
        for name, arguments in (("screen", ("still", "1.7")), ("kinds", ("kinds",))):
            with self.subTest(picture=name):
                taken = recorded[name]
                self.run_app(*arguments)
                path = self.package.parent / f"{name}.png"
                self.command("screenshot", "-o", path)
                found = samples(png_pixels(path.read_bytes()), taken)
                wanted = [[tuple(bytes.fromhex(row[i:i + 6])) for i in range(0, len(row), 6)] for row in taken["rows"]]
                self.assertEqual([len(row) for row in found], [len(row) for row in wanted])
                self.assertEqual(len(found), len(wanted))
                changed = [(column, row, a, b)
                           for row, (first, second) in enumerate(zip(found, wanted))
                           for column, (a, b) in enumerate(zip(first, second))
                           if max(abs(x - y) for x, y in zip(a, b)) > 1]
                self.assertEqual(changed[:5], [], f"{len(changed)} samples differ by more than one level")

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
