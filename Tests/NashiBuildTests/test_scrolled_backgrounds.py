# SPDX-License-Identifier: Apache-2.0
"""Style backgrounds across the edges of the safe area in scrolled content, in a session's picture."""
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import time
import unittest

from test_build import png_pixels
from test_live_session import Client

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 300

TONE, NEXT, WHITE = (240, 240, 247), (204, 26, 26), (255, 255, 255)
CONTAINERS = ("pinned", "unpinned", "row", "plain")
# Each case is the container, the height before the line, the scroll, the line's height (0 for its text's,
# about 20 points), the colors of rows of pixels, and the rows after the line, colored unless said.
# The safe area ends at 840 and the screen at 874.
CASES = (
    # A line at 832 is painted past 840, and the row after it has its own color.
    *((kind, 770, "rest", 0, {828: WHITE, 836: TONE, 845: TONE, 849: TONE, 860: NEXT}) for kind in CONTAINERS),
    *((kind, 770, "scrollTo", 0, {828: WHITE, 836: TONE, 849: TONE, 860: NEXT}) for kind in CONTAINERS),
    # Nothing is painted below a line's own frame.
    *((kind, 770, "rest", 0, {836: TONE, 849: TONE, 856: WHITE, 873: WHITE}, "clear") for kind in CONTAINERS),
    # A line that reaches past the screen is painted to its last row of pixels.
    ("pinned", 758, "rest", 60, {816: WHITE, 836: TONE, 845: TONE, 873: TONE}),
    # A list's line across 840, in the middle of a row of 44 points, ends where its own frame does.
    ("list", 770, "rest", 0, {838: WHITE, 848: TONE, 860: TONE, 870: WHITE}),
    # A drag by 40 brings a line from 862 across 840, and one by 70 a line from 122 across 62.
    ("plain", 800, "drag40", 0, {818: WHITE, 830: TONE, 839: TONE, 841: TONE, 850: NEXT}),
    ("row", 60, "drag70", 0, {45: WHITE, 55: TONE, 68: TONE, 85: NEXT}),
)


class ScrolledBackgroundTests(unittest.TestCase):
    def test_swiftui_scrolled_backgrounds_in_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-scrolled-backgrounds-") as scratch:
            executable = Path(scratch) / "scrolled-backgrounds"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIScrolledBackgrounds.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                deadline = time.monotonic() + HANG_LIMIT
                while True:
                    result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                            capture_output=True, text=True, timeout=HANG_LIMIT)
                    # A reading changes nothing, and a loaded machine can outlast its 5 seconds.
                    if args[0] == "screenshot" and "timed out" in result.stderr and time.monotonic() < deadline:
                        continue
                    break
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "scrolled-backgrounds", executable)
            for kind, lead, scroll, height, expected, *after in CASES:
                rows = after[0] if after else "colored"
                with self.subTest(kind=kind, lead=lead, scroll=scroll, height=height, rows=rows):
                    arguments = [option for argument in (kind, lead, scroll, height, rows)
                                 for option in ("--arg", str(argument))]
                    identifier = command("run", "scrolled-backgrounds", *arguments).strip()
                    session = Path(scratch) / ".nashi/sessions" / identifier
                    process = int((session / "pid").read_text())
                    client = None
                    try:
                        client = Client(session)
                        client.settle()
                        if scroll.startswith("drag"):
                            distance = int(scroll[4:])
                            # The first move starts the drag. Subsequent moves scroll by the distance
                            # needed to put the background at the sampled positions.
                            client.touch(Client.BEGAN, 0, 201, 612)
                            client.touch(Client.MOVED, 0, 201, 600)
                            for step in range(1, 11):
                                client.touch(Client.MOVED, 0, 201, 600 - distance * step / 10)
                                time.sleep(0.05)
                            # At rest under the finger, the lift flings nothing.
                            time.sleep(0.5)
                            client.touch(Client.ENDED, 0, 201, 600 - distance)
                        client.settle()
                        image = Path(scratch) / "picture.png"
                        command("screenshot", "-o", str(image), "--session", session.name)
                        read = png_pixels(image.read_bytes())
                        # Right of the text, in the middle of a point's row of pixels.
                        found = {y: read(380 * 3, y * 3 + 1) for y in expected}
                        wrong = {y: color for y, color in found.items()
                                 if any(abs(a - b) > 3 for a, b in zip(color, expected[y]))}
                        self.assertEqual(wrong, {})
                    finally:
                        if client:
                            client.close()
                        os.kill(process, signal.SIGKILL)
