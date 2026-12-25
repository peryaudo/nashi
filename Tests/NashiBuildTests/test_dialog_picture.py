# SPDX-License-Identifier: Apache-2.0
"""The parts an alert and a confirmation dialog draw, at their places in a session's picture."""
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

# The places are the oracle's (SwiftUI/Dialogs/alert_tree_snapshot, field_layout, dialog_tree_snapshot).
TITLE, MESSAGE = (71, 397, 260, 20), (71, 425, 260, 18)
KEEP, DELETE = (57, 463, 140, 48), (205, 463, 140, 48)
# The destructive button of an alert with a title alone, beside the added "Cancel".
DISCARD = (205, 451, 140, 48)
# The title of a sixteen-button alert, and its last button when scrolled to the end.
SIXTEEN, LAST = (71, 94, 260, 20), (57, 766, 288, 48)
FIELD_TITLE, FIELD, ENTER = (71, 228, 260, 20), (71, 271, 260, 35), (57, 332, 288, 48)


def luminance(color):
    return (color[0] + color[1] + color[2]) / 3


class DialogPictureTests(unittest.TestCase):
    def test_swiftui_dialogs_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-dialog-picture-") as scratch:
            executable = Path(scratch) / "dialog-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIDialogPicture.swift"),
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

            command("install", "dialog-picture", executable)
            identifier = command("run", "dialog-picture").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)
            client = Client(session)
            self.addCleanup(client.close)
            client.settle()

            def colors(x, y, width, height):
                return [client.pixel(column + 0.5, row + 0.5)[:3]
                        for row in range(y, y + height, 2)
                        for column in range(x, x + width, 2)]

            def dark(rect):
                return sum(luminance(color) < 110 for color in colors(*rect))

            def red(rect):
                return sum(color[0] > 200 and color[1] < 120 and color[2] < 120 for color in colors(*rect))

            def tap(x, y):
                client.touch(Client.BEGAN, 0, x, y)
                client.touch(Client.ENDED, 0, x, y)

            def middle(rect):
                return rect[0] + rect[2] / 2, rect[1] + rect[3] / 2

            def wait_for(line):
                deadline = time.monotonic() + HANG_LIMIT
                while line not in (session / "output.log").read_text().splitlines():
                    self.assertLess(time.monotonic(), deadline, line)
                    if client.arrives(0.05):
                        client.receive()
                        client.ready()

            # The alert: the dimmed page, the plate with its shadow, both texts and both buttons.
            client.until(lambda: dark(TITLE) > 8)
            self.assertEqual(client.pixel(8, 100)[:3], (204, 204, 204))
            self.assertGreater(luminance(client.pixel(60, 440)), 225)
            self.assertLess(luminance(client.pixel(201, 533)), 204)
            self.assertGreater(dark(TITLE), 8)
            self.assertGreater(sum(luminance(color) < 190 for color in colors(*MESSAGE)), 8)
            self.assertGreater(dark(KEEP), 8)
            self.assertEqual(red(KEEP), 0)
            self.assertGreater(red(DELETE), 8)
            # The plate of a button is darker than the plate around it.
            self.assertLess(luminance(client.pixel(DELETE[0] + 16, DELETE[1] + 24)), 225)

            tap(*middle(DELETE))
            wait_for("delete")
            wait_for("asking false")
            client.until(lambda: client.pixel(8, 100)[:3] == (255, 255, 255))
            self.assertEqual(dark(TITLE), 0)

            # The text field with its prompt above the button, with the keyboard up.
            tap(201, 112)
            client.until(lambda: dark(FIELD_TITLE) > 8)
            self.assertGreater(sum(luminance(color) < 215 for color in colors(FIELD[0], FIELD[1] + 8, 70, 20)), 8)
            self.assertLess(luminance(client.pixel(FIELD[0] + 200, FIELD[1] + 17)), 232)
            self.assertGreater(dark(ENTER), 8)
            # The field's own modifiers: typing runs `onChange`, and the return key no `onSubmit`.
            for text in ("a", "\n"):
                client.key(True, text)
                client.key(False, text)
            wait_for("name a")
            client.settle()
            tap(*middle(ENTER))
            wait_for("enter")
            typed = (session / "output.log").read_text().splitlines()
            self.assertIn("traits true true true", typed)
            self.assertNotIn("submit", typed)
            client.until(lambda: dark(FIELD_TITLE) == 0)

            # The dialog beside its button, without dimming the page, and closed by a tap outside.
            tap(201, 451)
            client.until(lambda: dark((110, 222, 180, 20)) > 8)
            self.assertGreater(sum(luminance(color) < 190 for color in colors(110, 250, 180, 38)), 8)
            self.assertGreater(dark((96, 308, 208, 48)), 8)
            self.assertGreater(red((96, 364, 208, 48)), 8)
            self.assertEqual(client.pixel(8, 800)[:3], (255, 255, 255))
            # Its plate, the arrow down to the button, the soft shadow around both and the buttons' plates.
            def shade(x, y):
                return luminance(client.pixel(x, y))

            self.assertTrue(243 < shade(90, 320) < 248, shade(90, 320))
            # The shadow is strongest beside the plate and fades to the page.
            self.assertLess(shade(70, 320), 242)
            self.assertTrue(shade(70, 320) < shade(30, 320) < shade(10, 320) < 255)
            # The arrow, in the plate's gray, points down to the button; the page is on both its sides.
            self.assertTrue(243 < shade(201, 432) < 248, shade(201, 432))
            self.assertLess(shade(170, 436), 242)
            self.assertLess(shade(232, 436), 242)
            # The plates of the buttons.
            for y in (332, 388):
                self.assertTrue(205 < shade(110, y) < 225, shade(110, y))
            tap(30, 800)
            wait_for("choosing false")
            client.until(lambda: dark((110, 222, 180, 20)) == 0)
            # An alert taller than the screen stops short of it and scrolls to its last button.
            client.until(lambda: client.pixel(8, 100)[:3] == (255, 255, 255))
            tap(201, 132)
            client.until(lambda: dark(SIXTEEN) > 8)
            self.assertLess(luminance(client.pixel(201, 66)), 210)
            self.assertGreater(luminance(client.pixel(201, 80)), 225)
            client.touch(Client.BEGAN, 0, 201, 700)
            for y in (600, 400, 200, 100):
                client.touch(Client.MOVED, 0, 201, y)
            client.touch(Client.ENDED, 0, 201, 100)
            client.settle()
            tap(*middle(LAST))
            wait_for("entry 16")

            # An alert's button closes the sheet or cover the alert is in, by either way of asking.
            client.until(lambda: dark(SIXTEEN) == 0)
            for y, closed in ((152, "sheet closed"), (173, "cover closed")):
                client.until(lambda: client.pixel(8, 100)[:3] == (255, 255, 255))
                tap(201, y)
                client.until(lambda: red(DISCARD) > 8)
                tap(*middle(DISCARD))
                wait_for(closed)
                client.until(lambda: client.pixel(8, 100)[:3] == (255, 255, 255) and red(DISCARD) == 0)
            # The page under them takes touches again.
            tap(201, 112)
            client.until(lambda: dark(FIELD_TITLE) > 8)

            logged = [line for line in (session / "output.log").read_text().splitlines() if not line.startswith("frame ")]
            self.assertEqual([line for line in logged if line in ("delete", "keep", "enter", "copy", "remove")],
                             ["delete", "enter"])


if __name__ == "__main__":
    unittest.main()
