# SPDX-License-Identifier: Apache-2.0
"""A screen without motion answers its first command soon, and a change of little costs little
(docs/spec/nashi/StillScreenCost.md). The screens are SwiftUIStillScreens.swift."""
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

from test_build import HANG_LIMIT

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
PROCESSOR_SECONDS = 10
DESCRIPTION = '''name: Still
options:
  bundleIdPrefix: org.nashi
targets:
  Still:
    type: application
    platform: iOS
    deploymentTarget: "18.0"
    sources: [Sources]
    info:
      path: Generated/Info.plist
      properties: {}
'''


def picture(width, height):
    """A PNG whose pixels change along both axes, so that none of it is one area of one color."""
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    reds = bytes((x * 7) % 251 for x in range(width))
    rows = bytearray()
    for y in range(height):
        row = bytearray(width * 3)
        row[0::3] = reds
        row[1::3] = bytes(((y * 5) % 256,)) * width
        row[2::3] = bytes((x + y) % 256 for x in range(width))
        rows += b"\0" + row
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(bytes(rows))) + chunk(b"IEND", b""))


class StillScreenCostTests(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-still-screen-")
        self.addCleanup(scratch.cleanup)
        self.package = Path(scratch.name)
        (self.package / "Sources").mkdir()
        (self.package / "project.yml").write_text(DESCRIPTION)
        (self.package / "Sources/App.swift").write_bytes((HERE / "SwiftUIStillScreens.swift").read_bytes())
        # An asset catalog: `Image` finds no loose file (docs/spec/SwiftUI/AssetImages.md).
        catalog = self.package / "Sources/Assets.xcassets"
        for name, size in (("backdrop", (1500, 3000)), ("badge", (300, 150))):
            image_set = catalog / (name + ".imageset")
            image_set.mkdir(parents=True)
            (image_set / (name + ".png")).write_bytes(picture(*size))
            (image_set / "Contents.json").write_text(json.dumps(
                {"images": [{"idiom": "universal", "filename": name + ".png"}],
                 "info": {"author": "xcode", "version": 1}}))
        (catalog / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}))
        self.environment = {key: value for key, value in os.environ.items()
                            if not key.startswith("NASHI_SYSTEM_FONT_")}
        self.command("build")

    def command(self, *arguments):
        """A `nashi` command's output. A reading or an input that the app was too busy to take is asked
        again, so that what fails a slow screen is the processor time it took."""
        deadline = time.monotonic() + HANG_LIMIT
        while True:
            result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=self.package, env=self.environment,
                                    capture_output=True, text=True, timeout=HANG_LIMIT)
            if (result.returncode != 0 and arguments[0] == "tree" and time.monotonic() < deadline
                    and ("no request server" in result.stderr or "timed out" in result.stderr)):
                self.assertNotIn(self.state(), ("Z", "X"), self.log())
                time.sleep(0.1)
                continue
            self.assertEqual(result.returncode, 0, result.stderr + self.log()[-2000:])
            return result.stdout

    def launch(self, *arguments):
        self.session = None
        identifier = self.command("run", *arguments).split()[-1]
        self.session = self.package / ".nashi/sessions" / identifier
        self.pid = int((self.session / "pid").read_text())
        self.addCleanup(os.kill, self.pid, signal.SIGKILL)

    def status(self):
        return Path(f"/proc/{self.pid}/stat").read_text().rpartition(")")[2].split()

    def state(self):
        return "" if getattr(self, "session", None) is None else self.status()[0]

    def log(self):
        return "" if getattr(self, "session", None) is None else (self.session / "output.log").read_text()

    def processor_seconds(self):
        return sum(map(int, self.status()[11:13])) / os.sysconf("SC_CLK_TCK")

    def test_the_first_tree_of_a_full_screen_comes_soon(self):
        self.launch()
        tree = json.loads(self.command("tree"))
        used = self.processor_seconds()
        self.assertEqual(tree["class"] if isinstance(tree, dict) else tree[0]["class"], "UIWindow")
        self.assertIn("BODY still", self.log().splitlines())
        self.assertLessEqual(used, PROCESSOR_SECONDS)

    def test_the_first_tree_of_texts_of_several_styles_comes_soon(self):
        self.launch("--arg", "styled")
        self.command("tree")
        used = self.processor_seconds()
        self.assertIn("BODY styled", self.log().splitlines())
        self.assertLessEqual(used, PROCESSOR_SECONDS)

    def test_a_text_out_of_sight_is_not_asked_for_its_paint(self):
        self.launch("--arg", "below")
        self.command("tree")
        self.assertIn("BODY below", self.log().splitlines())
        self.assertNotIn(self.state(), ("Z", "X"), self.log()[-2000:])

    def test_a_tap_that_types_a_page_is_answered_soon(self):
        self.launch("--arg", "page")
        self.command("tree")
        before = self.processor_seconds()
        # On the row's title.
        self.command("tap", "100,194")
        used = self.processor_seconds() - before
        lines = self.log().splitlines()
        letters = [int(line.split()[-1]) for line in lines if line.startswith("BODY page ")]
        # The five seconds of the settled clock after the tap pass most of the text, and many marks.
        self.assertGreaterEqual(max(letters, default=0), 100)
        self.assertGreaterEqual(lines.count("BODY mark"), 100)
        self.assertLessEqual(used, PROCESSOR_SECONDS)


if __name__ == "__main__":
    unittest.main()
