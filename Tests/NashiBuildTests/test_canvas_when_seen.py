# SPDX-License-Identifier: Apache-2.0
"""A screen whose motion never ends answers a command quickly, since a canvas is painted only when
a picture is read (docs/spec/SwiftUI/Canvas.md, "When pixels are made"). The tests need the target
built as `full`, as `make check` builds it, and are skipped on a tree of kind `work`."""
import json
import os
from pathlib import Path
import signal
import struct
import subprocess
import tempfile
import time
import unittest
import zlib

from test_build import HANG_LIMIT, png_pixels


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parents[1]
FONTS = REPOSITORY / "conformance/fonts"
# Every STEPth pixel each way, red, green and blue, deflated: the picture of each date as Nashi drew it
# when every pass painted the canvas (commit e2f882a969).
REFERENCE = HERE / "fixtures/canvas_when_seen_samples.json"
STEP = 17
PROCESSOR_LIMIT = 10.0
# What a process drawing 200 clips of a screen stays below; a mask kept for each clip takes 630 MB more.
MEMORY_LIMIT_KIB = 400 * 1024


def build_kind():
    """The kind of the target tree (harness/build-kinds.md); one from before there were kinds is full."""
    marker = REPOSITORY / ".build/nashi-target/kind"
    kind = marker.read_text() if marker.exists() else "full"
    if kind not in ("full", "work"):
        raise AssertionError(f"{marker} names no kind of build: {kind!r}")
    return kind


def samples(data):
    width, height = struct.unpack(">II", data[16:24])
    pixel = png_pixels(data)
    return bytes(channel for y in range(0, height, STEP) for x in range(0, width, STEP) for channel in pixel(x, y)[:3])


def elements(node):
    own = [element["label"] for element in node.get("accessibilityElements", [])]
    return own + [label for child in node["children"] for label in elements(child)]


class Session:
    def __init__(self, directory, executable, *arguments):
        self.directory = Path(directory)
        self.environment = dict(os.environ,
                                NASHI_SYSTEM_FONT_REGULAR=str(FONTS / "LiberationSans-Regular.ttf"),
                                NASHI_SYSTEM_FONT_BOLD=str(FONTS / "LiberationSans-Bold.ttf"))
        self.command("install", "canvas-screen", executable)
        self.arguments = ["--arg=" + argument for argument in arguments]

    def command(self, *arguments):
        result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=self.directory, env=self.environment,
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        if result.returncode != 0:
            raise AssertionError(result.stderr + self.log()[-4000:])
        return result.stdout

    def __enter__(self):
        self.name = json.loads(self.command("run", "canvas-screen", *self.arguments, "--json"))["session"]
        self.pid = int((self.directory / ".nashi/sessions" / self.name / "pid").read_text())
        return self

    def __exit__(self, *_):
        try:
            os.kill(self.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass

    def log(self):
        logs = sorted(self.directory.glob(".nashi/sessions/*/output.log"))
        return logs[-1].read_text() if logs else ""

    def processor_seconds(self):
        fields = Path(f"/proc/{self.pid}/stat").read_text().rsplit(")", 1)[1].split()
        return (int(fields[11]) + int(fields[12])) / os.sysconf("SC_CLK_TCK")

    def peak_memory_kib(self):
        status = Path(f"/proc/{self.pid}/status").read_text()
        return int(status.split("VmHWM:")[1].split()[0])

    def labels(self):
        return elements(json.loads(self.command("tree")))


@unittest.skipIf(build_kind() == "work", "limits and pictures of a build of kind full; this target is kind work")
class CanvasWhenSeenTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.scratch = tempfile.TemporaryDirectory(prefix="nashi-canvas-when-seen-")
        cls.executable = Path(cls.scratch.name) / "app"
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        compiled = subprocess.run(
            [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6", "-parse-as-library",
             *flags["swiftc_flags"], str(HERE / "SwiftUICanvasScreen.swift"), *flags["link_flags"],
             "-o", str(cls.executable)], capture_output=True, text=True, timeout=HANG_LIMIT)
        if compiled.returncode != 0:
            raise AssertionError(compiled.stderr)

    @classmethod
    def tearDownClass(cls):
        cls.scratch.cleanup()

    def test_a_start_and_a_tap_each_take_little_processor_time(self):
        with tempfile.TemporaryDirectory(prefix="nashi-canvas-when-seen-") as directory:
            with Session(directory, self.executable) as session:
                session.command("tree")
                self.assertLessEqual(session.processor_seconds(), PROCESSOR_LIMIT, "start")
                # The tree lists what the screen says once an accessibility client has read it.
                session.command("tree", "--bring-client")
                self.assertIn("Taps 0", session.labels())
                before = session.processor_seconds()
                session.command("tap", "201,776")
                labels = session.labels()
                self.assertLessEqual(session.processor_seconds() - before, PROCESSOR_LIMIT, "tap")
                self.assertIn("Taps 1", labels)

    def test_pictures_have_the_pixels_of_a_canvas_painted_in_each_pass(self):
        reference = json.loads(REFERENCE.read_text())
        self.assertEqual(sorted(reference), ["0.3", "11.2", "4.7"])
        for date, packed in reference.items():
            with self.subTest(date=date), tempfile.TemporaryDirectory(prefix="nashi-canvas-when-seen-") as directory:
                with Session(directory, self.executable, "-date", date) as session:
                    image = Path(directory) / "screen.png"
                    session.command("screenshot", "-o", str(image))
                    found = samples(image.read_bytes())
                expected = zlib.decompress(bytes.fromhex(packed))
                self.assertEqual(len(found), len(expected))
                differences = [abs(a - b) for a, b in zip(found, expected)]
                self.assertLessEqual(max(differences), 1, sum(difference > 1 for difference in differences))

    def test_a_picture_of_many_clips_holds_no_mask_longer_than_it_is_needed(self):
        with tempfile.TemporaryDirectory(prefix="nashi-canvas-when-seen-") as directory:
            with Session(directory, self.executable, "-clips") as session:
                image = Path(directory) / "screen.png"
                session.command("screenshot", "-o", str(image))
                peak = session.peak_memory_kib()
                data = image.read_bytes()
            self.assertLess(peak, MEMORY_LIMIT_KIB)
            pixel = png_pixels(data)
            blue, magenta, white = (0, 0, 255), (255, 0, 255), (255, 255, 255)
            for x, y, expected in ((100, 82, blue), (100, 86, magenta), (100, 790, magenta), (100, 794, blue),
                                   (100, 810, white), (300, 200, (0, 255, 0)), (230, 710, (255, 0, 0)),
                                   (270, 710, (0, 0, 255)), (260, 520, (255, 255, 0)), (285, 520, white),
                                   (230, 520, white)):
                with self.subTest(at=(x, y)):
                    found = tuple(pixel(3 * x + 1, 3 * y + 1)[:3])
                    self.assertTrue(all(abs(a - b) <= 2 for a, b in zip(found, expected)), (found, expected))

    def test_what_cannot_be_painted_ends_the_process_without_a_picture(self):
        for what, member in (("fill", "CGContext.addQuadCurve(to:control:)"), ("clip", "CGContext.addQuadCurve(to:control:)"),
                             ("image", "CGContext.draw(_:in:byTiling:)"),
                             ("wide", "CGContext.draw(_:in:byTiling:)"), ("wide blur", "CGContext.draw(_:in:byTiling:)")):
            with self.subTest(what=what), tempfile.TemporaryDirectory(prefix="nashi-canvas-when-seen-") as directory:
                session = Session(directory, self.executable, "-trap", what)
                # No picture is asked for: the renderer's call alone has to end the process.
                launched = subprocess.run([REPOSITORY / "nashi", "run", "canvas-screen", *session.arguments],
                                          cwd=directory, env=session.environment, capture_output=True, text=True,
                                          timeout=HANG_LIMIT)
                expected = "unimplemented API reached: " + member
                deadline = time.monotonic() + HANG_LIMIT
                while expected not in launched.stderr + session.log():
                    self.assertLess(time.monotonic(), deadline, launched.stderr + session.log()[-2000:])
                    time.sleep(0.1)

    def test_a_slow_renderer_skips_entries_and_lets_input_in_between_passes(self):
        with tempfile.TemporaryDirectory(prefix="nashi-canvas-when-seen-") as directory:
            with Session(directory, self.executable, "-slow", "200") as session:
                session.command("tree")
                session.command("tree", "--bring-client")
                session.command("clock", "mode", "realtime")

                def lines():
                    return [line.split() for line in session.log().splitlines() if line.startswith(("pass ", "tapped"))]

                def wait(condition):
                    deadline = time.monotonic() + HANG_LIMIT
                    while not condition(lines()):
                        self.assertLess(time.monotonic(), deadline, session.log()[-2000:])
                        time.sleep(0.05)

                def passes(found):
                    return sum(line[0] == "pass" for line in found)

                # The first tap turns the renderer slow.
                session.command("tap", "201,776")
                for number in (2, 3, 4):
                    wait(lambda found: passes(found) >= 3 * number)
                    before = passes(lines())
                    session.command("tap", "201,776")
                    wait(lambda found: [line[0] for line in found].count("tapped") >= number)
                    found = lines()
                    at = [index for index, line in enumerate(found) if line[0] == "tapped"][number - 1]
                    # A tap waits for passes under way while the command starts, not for every entry that
                    # came due: a second holds 120 entries and 5 passes.
                    self.assertLessEqual(passes(found[:at]) - before, 25)
                    wait(lambda found: passes(found[at:]) >= 1)
                    self.assertIn("Taps %d" % number, session.labels())
                dates = [float(line[1]) for line in lines() if line[0] == "pass"]
                # A pass takes 0.2 s and an entry comes every 1/120 s: the dates of the entries between are left out.
                self.assertGreaterEqual(len(dates), 12)
                self.assertGreaterEqual(min(b - a for a, b in zip(dates[1:], dates[2:])), 0.19, dates)


if __name__ == "__main__":
    unittest.main()
