# SPDX-License-Identifier: Apache-2.0
"""The menus of a session: opening, the entries in the tree and the picture, their actions and closing."""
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
BUTTON = 1


class MenuPictureTests(unittest.TestCase):
    def test_swiftui_menus_in_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-menus-") as scratch:
            executable = Path(scratch) / "menus-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIMenusPicture.swift"),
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

            command("install", "menus-picture", executable)
            identifier = command("run", "menus-picture").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)

            def lines():
                return (session / "output.log").read_text().splitlines()

            def ran():
                return [line for line in lines() if not line.startswith("frame ")]

            def wait_for(condition, what):
                deadline = time.monotonic() + HANG_LIMIT
                while not condition():
                    self.assertLess(time.monotonic(), deadline, what)
                    time.sleep(0.05)

            wait_for(lambda: len([line for line in lines() if line.startswith("frame ")]) == 5, "frames")
            frames = {line.split()[1]: [float(value) for value in line.split()[2:]]
                      for line in lines() if line.startswith("frame ")}

            def middle(name):
                x, y, width, height = frames[name]
                return x + width / 2, y + height / 2

            def nodes():
                def visit(node):
                    yield node
                    for child in node.get("children", []):
                        yield from visit(child)
                document = json.loads(command("tree"))
                for root in document if isinstance(document, list) else [document]:
                    yield from visit(root)

            def texts():
                """The texts of the tree and where they stand, those of the open menu among them."""
                return {node["text"]["string"]: node["rootFrame"] for node in nodes() if "text" in node}

            def entries():
                return {node["accessibility"]["label"]: node for node in nodes()
                        if node.get("accessibility", {}).get("traits", 0) & BUTTON}

            def tap(x, y):
                command("tap", f"{x},{y}")

            client = Client(session)
            self.addCleanup(client.close)
            # The client's fingers are taken once it has a picture.
            client.settle()
            picture = []

            def look():
                image = Path(scratch) / "picture.png"
                command("screenshot", "-o", str(image))
                picture[:] = [png_pixels(image.read_bytes())]

            def pixel(x, y):
                return tuple(picture[0](int(x * 3), int(y * 3))[:3])

            def colors(frame):
                x, y, width, height = frame
                return [pixel(column + 0.5, row + 0.5)
                        for row in range(int(y), int(y + height)) for column in range(int(x), int(x + width))]

            def inked(frame, ink, tolerance=40):
                return sum(max(abs(a - b) for a, b in zip(color, ink)) <= tolerance for color in colors(frame))

            def held(name, seconds):
                client.touch(Client.BEGAN, 0, *middle(name))
                time.sleep(seconds)

            def release(name):
                client.touch(Client.ENDED, 0, *middle(name))

            # A tap opens a menu without a primary action, and its items stand in the order declared
            # under their source.
            self.assertEqual(texts(), {})
            tap(*middle("Actions"))
            found = texts()
            self.assertEqual(sorted(found), sorted(["First", "Delete", "Group", "Star", "Off", "More"]))
            tops = [found[title][1] for title in ("First", "Delete", "Group", "Star", "Off", "More")]
            self.assertEqual(tops, sorted(tops))
            self.assertGreater(found["First"][1], frames["Actions"][1] + frames["Actions"][3])
            self.assertEqual(sorted(entries()), sorted(["First", "Delete", "Star", "Off", "More"]))
            self.assertTrue(entries()["Off"]["accessibility"]["traits"] & (1 << 8))
            # Every part is drawn where the tree has it: titles, the header, the destructive title in
            # red, the symbol before its title, the submenu's chevron and the shadow around the plate.
            look()
            for title, ink in (("First", (0, 0, 0)), ("Delete", (255, 56, 60)), ("Star", (0, 0, 0)),
                               ("More", (0, 0, 0))):
                self.assertGreater(inked(found[title], ink, 60), 8, title)
            self.assertGreater(inked(found["Group"], (138, 138, 142), 40), 8)
            self.assertEqual(inked(found["First"], (255, 56, 60), 60), 0)
            star = found["Star"]
            self.assertGreater(inked([star[0] - 36, star[1] - 2, 26, star[3] + 4], (0, 0, 0), 90), 8)
            plate = [node for node in nodes() if node["layer"]["cornerRadius"] == 14]
            self.assertEqual(len(plate), 1)
            left, top, width, height = plate[0]["rootFrame"]
            self.assertEqual(width, 250)
            more = found["More"]
            self.assertGreater(inked([left + width - 30, more[1] - 2, 16, more[3] + 4], (0, 0, 0), 140), 4)
            below = pixel(left + width / 2, top + height + 10)
            far = pixel(left + width / 2, 850)
            self.assertEqual(far, (255, 255, 255))
            self.assertLess(sum(below), sum(far) - 6, "no shadow under the plate")

            # A disabled item does nothing and keeps the menu open.
            tap(*middle_of(found["Off"]))
            self.assertIn("Off", texts())
            # A submenu shows its items in place and keeps the menu open.
            tap(*middle_of(found["More"]))
            inner = texts()
            self.assertEqual(sorted(inner), ["Custom", "Deep", "More"])
            tap(*middle_of(inner["Custom"]))
            wait_for(lambda: ran() == ["custom"], ran())
            self.assertEqual(texts(), {})

            # The action of an item runs once and closes the menu.
            tap(*middle("Actions"))
            tap(*middle_of(texts()["First"]))
            wait_for(lambda: ran() == ["custom", "first"], ran())
            self.assertEqual(texts(), {})
            # A tap beside the menu closes it and reaches nothing under it.
            tap(*middle("Actions"))
            self.assertIn("First", texts())
            tap(*middle("Actions"))
            self.assertEqual(texts(), {})
            self.assertEqual(ran(), ["custom", "first"])

            # With a primary action a tap runs it; a long press opens the menu while the finger stays.
            tap(*middle("Primary"))
            wait_for(lambda: ran()[-1] == "primary", ran())
            self.assertEqual(texts(), {})
            held("Primary", 1.5)
            self.assertIn("Second", texts())
            release("Primary")
            client.wait_until_read()
            self.assertIn("Second", texts())
            tap(*middle_of(texts()["Second"]))
            wait_for(lambda: ran()[-1] == "second", ran())
            self.assertEqual(ran().count("primary"), 1)

            # A context menu opens on a long press beside a picture of its view.
            tap(*middle("Hold"))
            self.assertEqual(texts(), {})
            held("Hold", 1.5)
            found = texts()
            self.assertIn("Copy", found)
            release("Hold")
            look()
            pictures = [node for node in nodes() if node["class"] == "UIImageView"
                        and all(abs(a - b) < 0.1 for a, b in zip(node["rootFrame"][2:], frames["Hold"][2:]))]
            self.assertEqual(len(pictures), 1)
            lifted = pictures[0]["rootFrame"]
            self.assertLess(lifted[1], found["Copy"][1])
            self.assertGreater(inked(lifted, (0, 0, 0), 90), 8, "the lifted view's text")
            tap(*middle_of(found["Copy"]))
            wait_for(lambda: ran()[-1] == "copy", ran())

            # A short tap on a button with a context menu runs it; a long press shows the custom
            # preview above the menu and does not run it.
            tap(*middle("Tappable"))
            wait_for(lambda: ran()[-1] == "tappable", ran())
            count = len(ran())
            held("Tappable", 1.5)
            found = texts()
            self.assertIn("Other", found)
            release("Tappable")
            look()
            green = [(x, y) for y in range(0, 874, 4) for x in range(0, 402, 4)
                     if pixel(x, y)[1] > 200 and max(pixel(x, y)[0], pixel(x, y)[2]) < 40]
            columns, rows = [x for x, _ in green], [y for _, y in green]
            self.assertTrue(90 <= max(columns) - min(columns) <= 100, (min(columns), max(columns)))
            self.assertTrue(50 <= max(rows) - min(rows) <= 60, (min(rows), max(rows)))
            self.assertLess(max(rows), found["Other"][1])
            self.assertEqual(len(ran()), count)
            tap(5, 860)
            self.assertEqual(texts(), {})

            # A menu without an item is not presented.
            held("Empty", 1.5)
            release("Empty")
            client.wait_until_read()
            self.assertEqual(texts(), {})


def middle_of(frame):
    x, y, width, height = frame
    return x + width / 2, y + height / 2


if __name__ == "__main__":
    unittest.main()
