# SPDX-License-Identifier: Apache-2.0
"""The menus of a session: opening, the entries in the tree and the picture, their actions and closing."""
import json
import os
from pathlib import Path
import signal
import struct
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
            session = None

            def launch(*arguments, frames):
                nonlocal session
                options = [option for argument in arguments for option in ("--arg", argument)]
                identifier = command("run", "menus-picture", *options).strip()
                session = Path(scratch) / ".nashi/sessions" / identifier
                self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)
                wait_for(lambda: len(placed()) == frames, "frames")
                return placed()

            def placed():
                return {line.split()[1]: [float(value) for value in line.split()[2:]]
                        for line in lines() if line.startswith("frame ")}

            def lines():
                return (session / "output.log").read_text().splitlines()

            def ran():
                return [line for line in lines() if not line.startswith("frame ")]

            def wait_for(condition, what):
                deadline = time.monotonic() + HANG_LIMIT
                while not condition():
                    self.assertLess(time.monotonic(), deadline, what)
                    time.sleep(0.05)

            frames = launch(frames=6)

            def middle(name):
                x, y, width, height = frames[name]
                return x + width / 2, y + height / 2

            def nodes():
                def visit(node):
                    yield node
                    for child in node.get("children", []):
                        yield from visit(child)
                document = json.loads(command("tree", "--session", session.name))
                for root in document if isinstance(document, list) else [document]:
                    yield from visit(root)

            def texts():
                """The texts of the tree and where they stand, those of the open menu among them."""
                return {node["text"]["string"]: node["rootFrame"] for node in nodes() if "text" in node}

            def entries():
                return {node["accessibility"]["label"]: node for node in nodes()
                        if node.get("accessibility", {}).get("traits", 0) & BUTTON}

            def tap(x, y):
                # On the live stream, with times of its own: no load can make it a long press. Both in one
                # write, so no frame comes between them: in scrolling content one loses the tap (the gaps file).
                at = time.monotonic()
                client.socket.sendall(b"".join(struct.pack(">BBBddd", 4, phase, 0, x, y, at + later)
                                               for phase, later in ((Client.BEGAN, 0), (Client.ENDED, 0.05))))
                client.wait_until_read()

            client = None

            def connect():
                nonlocal client
                client = Client(session)
                self.addCleanup(client.close)
                # The client's fingers are taken once it has a picture.
                client.settle()

            connect()
            picture = []

            def look():
                image = Path(scratch) / "picture.png"
                command("screenshot", "-o", str(image), "--session", session.name)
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
            # from the top of their source down.
            self.assertEqual(texts(), {})
            # The closed views draw their labels where they stand.
            look()
            for name, ink in (("Actions", (0, 136, 255)), ("Primary", (0, 136, 255)), ("Hold", (0, 0, 0)),
                              ("Tappable", (0, 136, 255)), ("Empty", (0, 0, 0))):
                self.assertGreater(inked(frames[name], ink, 60), 8, name)
            tap(*middle("Actions"))
            found = texts()
            order = ["First", "Delete", "Share", "With others", "Group", "Star", "Off", "More"]
            self.assertEqual(sorted(found), sorted(order))
            tops = [found[title][1] for title in order]
            self.assertEqual(tops, sorted(tops))
            self.assertGreater(found["First"][1], frames["Actions"][1])
            self.assertEqual(sorted(entries()), sorted(["First", "Delete", "Share", "Star", "Off", "More"]))
            self.assertTrue(entries()["Off"]["accessibility"]["traits"] & (1 << 8))
            # Every part is drawn where the tree has it: titles, the header, the destructive title in
            # red, the symbol before its title, the submenu's chevron and the shadow around the plate.
            look()
            for title, ink in (("First", (0, 0, 0)), ("Delete", (255, 56, 60)), ("Star", (0, 0, 0)),
                               ("More", (0, 0, 0))):
                self.assertGreater(inked(found[title], ink, 60), 8, title)
            self.assertGreater(inked(found["Group"], (138, 138, 142), 40), 8)
            self.assertEqual(inked(found["First"], (255, 56, 60), 60), 0)
            # A subtitle stands under its title, in the secondary color.
            self.assertGreater(inked(found["Share"], (0, 0, 0), 60), 8)
            self.assertGreater(inked(found["With others"], (138, 138, 142), 40), 8)
            self.assertEqual(inked(found["With others"], (0, 0, 0), 60), 0)
            # A line stands between the groups, before the header and before the submenu.
            lines_drawn = [node["rootFrame"] for node in nodes()
                           if node["rootFrame"][2:] == [202, 1]]
            self.assertEqual(len(lines_drawn), 2)
            for x, y, width, _ in lines_drawn:
                self.assertLess(sum(pixel(x + width / 2, y + 0.5)), 3 * 250)
                self.assertEqual(pixel(x + width / 2, y - 2.5), (250, 250, 250))
            self.assertTrue(found["Delete"][1] < lines_drawn[0][1] < found["Group"][1])
            self.assertTrue(found["Off"][1] < lines_drawn[1][1] < found["More"][1])
            star = found["Star"]
            self.assertGreater(inked([star[0] - 36, star[1] - 2, 26, star[3] + 4], (0, 0, 0), 90), 8)
            plate = [node for node in nodes() if node["layer"]["cornerRadius"] == 34]
            self.assertEqual(len(plate), 1)
            left, top, width, height = plate[0]["rootFrame"]
            self.assertEqual(width, 250)
            more = found["More"]
            self.assertGreater(inked([left + width - 37, more[1] - 2, 13, more[3] + 4], (0, 0, 0), 140), 4)
            below = pixel(left + width / 2, top + height + 10)
            far = pixel(left + width / 2, 850)
            self.assertEqual(far, (255, 255, 255))
            self.assertLess(sum(below), sum(far) - 6, "no shadow under the plate")
            # The plate lies on its source, top on top, and the source is not seen.
            source = frames["Actions"]
            self.assertAlmostEqual(top, source[1], delta=0.5)
            self.assertEqual(inked(source, (0, 136, 255), 60), 0)
            # Its corners have a radius of 34, not less: seven points in from both sides is outside, where
            # the shadow under the plate shows.
            for x in (left + 7, left + width - 7):
                self.assertLess(sum(pixel(x, top + height - 7)), 3 * 247)
            self.assertEqual(pixel(left + width / 2, top + height - 2), (250, 250, 250))
            self.assertEqual(pixel(left + width / 2, top + 2), (250, 250, 250))
            # Separators stand 24 points in from both sides.
            for x, y, line_width, _ in lines_drawn:
                self.assertEqual((x - left, line_width), (24, 202))
                self.assertLess(sum(pixel(x + 1, y + 0.5)), 3 * 250)
                self.assertLess(sum(pixel(x + line_width - 2, y + 0.5)), 3 * 250)
                self.assertEqual(pixel(x - 2, y + 0.5), (250, 250, 250))
                self.assertEqual(pixel(x + line_width + 1, y + 0.5), (250, 250, 250))
            # Rows are 42 points high, with 10 above the first, below the last and about a line.
            rows = {name: node["rootFrame"] for name, node in entries().items()}
            for name in ("First", "Delete", "Star", "Off", "More"):
                self.assertEqual(rows[name][2:], [250, 42], name)
            self.assertAlmostEqual(rows["First"][1] - top, 10, delta=0.5)
            self.assertAlmostEqual(top + height - rows["More"][1] - rows["More"][3], 10, delta=0.5)
            self.assertAlmostEqual(lines_drawn[0][1] - rows["Share"][1] - rows["Share"][3], 10, delta=0.5)
            self.assertAlmostEqual(rows["More"][1] - lines_drawn[1][1] - 1, 10, delta=0.5)
            # A row with a subtitle is 58 high, the subtitle 21 below the title.
            self.assertAlmostEqual(rows["Share"][3], 58, delta=0.2)
            self.assertAlmostEqual(found["With others"][1] - found["Share"][1], 21, delta=0.2)
            # An icon moves in the items of its group alone.
            for title, column in (("First", 28), ("Delete", 28), ("Share", 28), ("Group", 28), ("Star", 60),
                                  ("Off", 60), ("More", 28)):
                self.assertAlmostEqual(found[title][0] - left, column, delta=0.5, msg=title)
            # The plate is just off white, and its shadow is faint and wide.
            self.assertEqual(pixel(left + width - 40, rows["First"][1] + 20), (250, 250, 250))
            beside = pixel(left - 2, top + height / 2)
            self.assertTrue(3 * 238 < sum(beside) < 3 * 250, beside)
            self.assertLess(sum(pixel(left - 20, top + height / 2)), 3 * 255)

            # A disabled item does nothing and keeps the menu open.
            tap(*middle_of(found["Off"]))
            self.assertIn("Off", texts())
            # A submenu shows its items in place and keeps the menu open.
            tap(*middle_of(found["More"]))
            inner = texts()
            self.assertEqual(sorted(inner), ["Custom", "Deep", "More"])
            look()
            head = inner["More"]
            self.assertLess(head[1], inner["Deep"][1])
            self.assertGreater(inked(head, (0, 0, 0), 60), 8, "the submenu's heading")
            self.assertGreater(inked([left + width - 38, head[1] - 2, 14, head[3] + 4], (0, 0, 0), 140), 4, "its chevron")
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
            tap(*middle("Out"))
            self.assertEqual(texts(), {})
            self.assertEqual(ran(), ["custom", "first"])
            tap(*middle("Out"))
            wait_for(lambda: ran() == ["custom", "first", "out"], ran())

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
            # The app behind is dimmed, and the lifted view casts a shadow on it.
            far = pixel(30, 150)
            for channel, recorded in zip(far, (206, 206, 210)):
                self.assertAlmostEqual(channel, recorded, delta=1, msg=far)
            self.assertLess(sum(pixel(lifted[0] - 6, lifted[1] + lifted[3] / 2)), sum(far) - 3)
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
            # The preview's own shape rounds it: its corner is not green, the middle of its top is.
            self.assertNotIn((min(columns), min(rows)), green)
            self.assertNotIn((max(columns), min(rows)), green)
            self.assertLess(max(rows), found["Other"][1])
            self.assertEqual(len(ran()), count)
            tap(5, 860)
            self.assertEqual(texts(), {})

            # A menu without an item is not presented.
            held("Empty", 1.5)
            release("Empty")
            client.wait_until_read()
            self.assertEqual(texts(), {})

            # A view too tall to be lifted whole is made smaller, and the menu keeps its room.
            launch("tall", frames=0)
            connect()
            client.touch(Client.BEGAN, 0, 201, 450)
            time.sleep(1.5)
            client.touch(Client.ENDED, 0, 201, 450)
            client.wait_until_read()
            found = texts()
            self.assertIn("Tall item", found)
            self.assertLess(found["Tall item"][1] + found["Tall item"][3], 840)
            tap(*middle_of(found["Tall item"]))
            wait_for(lambda: ran() == ["tall"], ran())

            # A menu above its source keeps the declared order in a list, and turns it elsewhere.
            for mode, declared in (("list", True), ("low", False)):
                low = launch(mode, frames=1)["Low"]
                connect()
                tap(low[0] + low[2] / 2, low[1] + low[3] / 2)
                # A list is a scroll view, which may hand a tap on after it has answered a reading.
                wait_for(lambda: "One" in texts(), mode)
                found = texts()
                self.assertLess(found["One"][1], low[1], mode)
                self.assertEqual(found["One"][1] < found["Two"][1], declared, mode)

            # A drag of a sheet from a view with a context menu opens nothing, however long it lasts.
            launch("sheet", frames=1)
            connect()
            client.touch(Client.BEGAN, 0, 201, 200)
            client.touch(Client.MOVED, 0, 201, 260)
            time.sleep(1.5)
            self.assertNotIn("Held", texts())
            client.touch(Client.ENDED, 0, 201, 260)
            client.wait_until_read()
            self.assertNotIn("Held", texts())

            def sheet_top():
                """The first point down the middle of the screen that the sheet's yellow has."""
                look()
                return next(y for y in range(0, 874, 2)
                            if min(pixel(201, y)[:2]) > 150 and pixel(201, y)[2] < 60)

            # Nor does a slide after the menu has opened move the sheet.
            resting = sheet_top()
            client.touch(Client.BEGAN, 0, 201, 200)
            time.sleep(1.5)
            self.assertIn("Held", texts())
            client.touch(Client.MOVED, 0, 201, 320)
            client.touch(Client.ENDED, 0, 201, 320)
            client.wait_until_read()
            tap(5, 860)
            wait_for(lambda: "Held" not in texts(), "closed")
            self.assertEqual(sheet_top(), resting)

            # Inside a scroll view a menu keeps the declared order above its source, and runs its item.
            low = launch("scroll", frames=2)["Low"]
            connect()
            tap(low[0] + low[2] / 2, low[1] + low[3] / 2)
            wait_for(lambda: "One" in texts(), "scrolled menu")
            found = texts()
            self.assertLess(found["One"][1], low[1])
            self.assertLess(found["One"][1], found["Two"][1])
            tap(*middle_of(found["One"]))
            wait_for(lambda: ran() == ["one"], ran())

            # A drag of the scroll view from a view with a context menu scrolls it and opens nothing.
            def yellow():
                look()
                red, green, blue = pixel(201, 230)
                return min(red, green) > 150 and blue < 60

            self.assertTrue(yellow())
            client.touch(Client.BEGAN, 0, 201, 200)
            client.touch(Client.MOVED, 0, 201, 170)
            client.touch(Client.MOVED, 0, 201, 100)
            time.sleep(1.5)
            self.assertNotIn("Held", texts())
            client.touch(Client.ENDED, 0, 201, 100)
            client.wait_until_read()
            self.assertNotIn("Held", texts())
            wait_for(lambda: not yellow(), "scrolled")


def middle_of(frame):
    x, y, width, height = frame
    return x + width / 2, y + height / 2


if __name__ == "__main__":
    unittest.main()
