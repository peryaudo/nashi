# SPDX-License-Identifier: Apache-2.0
"""The parts the buttons draw, at their places in a session's picture and under an injected finger."""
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

ACCENT, WHITE, RED = (0, 136, 255), (255, 255, 255), (255, 56, 60)
BLACK, GRAY_PLATE, DIM = (0, 0, 0), (233, 233, 235), (194, 194, 197)
TITLES = ["Automatic", "Plain", "Bordered", "Prominent", "Delete", "Disabled", "Custom"]


def close(color, expected, tolerance=3):
    return all(abs(a - b) <= tolerance for a, b in zip(color, expected))


class ButtonPictureTests(unittest.TestCase):
    def test_swiftui_buttons_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-button-picture-") as scratch:
            executable = Path(scratch) / "button-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIButtonPicture.swift"),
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

            command("install", "button-picture", executable)
            identifier = command("run", "button-picture").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)

            def logged():
                return [line for line in (session / "output.log").read_text().splitlines()
                        if not line.startswith("frame ")]

            deadline = time.monotonic() + HANG_LIMIT
            while len(lines := [line.split() for line in (session / "output.log").read_text().splitlines()
                                if line.startswith("frame ")]) < len(TITLES) + 13:
                self.assertLess(time.monotonic(), deadline, lines)
                time.sleep(0.05)
            frames = {line[1]: [float(value) for value in line[2:]] for line in lines}
            self.assertEqual(sorted(frames), sorted(TITLES + ["Picture", "Reading", "Off", "Bar", "BarTinted", "Symbol",
                                                     "SymbolOff", "Round", "Faded",
                                                     "BarSymbol", "BarSymbolTinted", "BarSymbolDrop", "BarTemplate"]))
            client = Client(session)
            self.addCleanup(client.close)
            client.settle()

            def colors(x, y, width, height):
                return [client.pixel(column + 0.5, row + 0.5)[:3]
                        for row in range(int(y), int(y + height))
                        for column in range(int(x), int(x + width))]

            # A platter is left out to 12 by 7 points from each side, which also leaves out the
            # page around its rounded ends.
            def glyphs(title, expected):
                x, y, width, height = frames[title]
                if title not in ("Automatic", "Plain"):
                    x, y, width, height = x + 12, y + 7, width - 24, height - 14
                found = sum(close(color, expected, 24) for color in colors(x, y, width, height))
                self.assertGreater(found, 8, (title, expected))

            # Halfway up the button, just inside its leading end.
            def platter(title):
                x, y, _, height = frames[title]
                return client.pixel(x + 6, y + height / 2)[:3]

            # A style's own environment and state: the enabled one has appeared, the other is disabled.
            def middle_color(title):
                x, y, width, height = frames[title]
                return client.pixel(x + width / 2, y + height / 2)[:3]

            client.until(lambda: middle_color("Reading") == (0, 0, 255))
            self.assertEqual(middle_color("Off"), (255, 0, 0))
            # A prominent button in the bar keeps its white title.
            x, y, width, height = frames["Bar"]
            inner = colors(x + 8, y + 4, width - 16, height - 8)
            self.assertGreater(sum(close(color, WHITE, 24) for color in inner), 8)
            self.assertEqual(sum(close(color, BLACK, 24) for color in inner), 0)
            # In the bar a symbol takes the content color of a bordered style, and a template image
            # of a borderless button the label color, under a destructive role too.
            for title, content in (("BarSymbol", WHITE), ("BarSymbolTinted", WHITE), ("BarSymbolDrop", RED),
                                   ("BarTemplate", BLACK)):
                x, y, width, height = frames[title]
                found = sum(close(color, content, 24) for color in colors(x + 8, y + 4, width - 16, height - 8))
                self.assertGreater(found, 8, title)
            # A tinted title in the bar is drawn in the tint.
            x, y, width, height = frames["BarTinted"]
            self.assertGreater(sum(close(color, (255, 0, 0), 24) for color in colors(x, y, width, height)), 8)
            # The icon of a title and system image stands first in its platter and the title follows;
            # a circle shows the icon alone, in a frame no wider than the icon's.
            for title, content in (("Symbol", WHITE), ("SymbolOff", DIM)):
                x, y, width, height = frames[title]
                for left, span in ((x + 12, 20), (x + 40, width - 52)):
                    found = sum(close(color, content, 24) for color in colors(left, y + 7, span, height - 14))
                    self.assertGreater(found, 8, (title, left))
            x, y, width, height = frames["Round"]
            self.assertLess(width, frames["Symbol"][2] - 40)
            # The icon alone is at most as high as the whole label.
            self.assertLessEqual(height, frames["Symbol"][3])
            self.assertGreater(height, frames["Symbol"][3] - 1)
            inner = colors(x + width / 2 - 10, y + height / 2 - 10, 20, 20)
            self.assertGreater(sum(close(color, WHITE, 24) for color in inner), 8)
            glyphs("Automatic", ACCENT)
            glyphs("Plain", BLACK)
            for title, fill, content in (("Bordered", GRAY_PLATE, ACCENT), ("Prominent", ACCENT, WHITE),
                                         ("Delete", GRAY_PLATE, RED), ("Disabled", GRAY_PLATE, DIM)):
                self.assertTrue(close(platter(title), fill), (title, platter(title)))
                glyphs(title, content)
            # The image of 40 by 20 points stands 12 and 7 inside its platter, white.
            x, y, width, height = frames["Picture"]
            self.assertEqual((width, height), (64, 34))
            self.assertTrue(all(close(color, WHITE) for color in colors(x + 13, y + 8, 38, 18)))
            self.assertTrue(close(platter("Picture"), ACCENT), platter("Picture"))
            # A disabled bordered button draws a color of its own at three quarters over its platter.
            self.assertTrue(close(middle_color("Faded"), (58, 58, 59)), middle_color("Faded"))
            self.assertTrue(close(platter("Faded"), GRAY_PLATE), platter("Faded"))

            def custom():
                x, y, _, height = frames["Custom"]
                return client.pixel(x + 10, y + height / 2)[:3]

            def middle(title):
                x, y, width, height = frames[title]
                return x + width / 2, y + height / 2

            # Down on the custom button: its style is told, and tells again when the finger leaves.
            self.assertEqual(custom(), (0, 255, 0))
            client.touch(Client.BEGAN, 0, *middle("Custom"))
            client.until(lambda: custom() == (255, 0, 0))
            client.touch(Client.MOVED, 0, 20, 100)
            client.until(lambda: custom() == (0, 255, 0))
            client.touch(Client.MOVED, 0, *middle("Custom"))
            client.until(lambda: custom() == (255, 0, 0))
            client.touch(Client.ENDED, 0, *middle("Custom"))
            client.until(lambda: custom() == (0, 255, 0))
            # A built-in style dims under the finger, and a lift off the button runs nothing.
            client.touch(Client.BEGAN, 0, *middle("Prominent"))
            client.until(lambda: not close(platter("Prominent"), ACCENT))
            dimmed = platter("Prominent")
            self.assertTrue(all(a >= b for a, b in zip(dimmed, ACCENT)) and dimmed[0] > 100, dimmed)
            client.touch(Client.MOVED, 0, 20, 100)
            client.until(lambda: close(platter("Prominent"), ACCENT))
            client.touch(Client.ENDED, 0, 20, 100)
            client.touch(Client.BEGAN, 0, *middle("Disabled"))
            client.touch(Client.ENDED, 0, *middle("Disabled"))
            client.touch(Client.BEGAN, 0, *middle("SymbolOff"))
            client.touch(Client.ENDED, 0, *middle("SymbolOff"))
            client.touch(Client.BEGAN, 0, *middle("Symbol"))
            client.touch(Client.ENDED, 0, *middle("Symbol"))
            client.touch(Client.BEGAN, 0, *middle("Bordered"))
            client.touch(Client.ENDED, 0, *middle("Bordered"))
            deadline = time.monotonic() + HANG_LIMIT
            while "bordered" not in logged():
                self.assertLess(time.monotonic(), deadline, logged())
                if client.arrives(0.05):
                    client.receive()
                    client.ready()
            self.assertEqual(logged(), ["custom", "remove", "bordered"])


if __name__ == "__main__":
    unittest.main()
