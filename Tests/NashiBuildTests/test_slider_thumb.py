# SPDX-License-Identifier: Apache-2.0
"""Slider and toggle thumbs in session screenshots."""
import shutil
import tempfile
import unittest
from pathlib import Path

from test_accessibility_modifiers import Session
from test_build import png_pixels
from test_live_session import Client

APP = Path(__file__).resolve().parents[1] / "SliderThumbApp"


def controls(node):
    if node["class"] in ("UISlider", "UISwitch"):
        yield node
    for child in node["children"]:
        yield from controls(child)


class SliderThumbTests(unittest.TestCase):
    def row_controls(self, tree, sheet):
        nodes = list(controls(tree))
        if sheet:
            # The presented content follows the presenter in the window tree.
            nodes = nodes[-5:]
        self.assertEqual([n["class"] for n in nodes], ["UISlider"] * 3 + ["UISwitch"] * 2)
        return nodes

    def drag(self, session, x, y):
        client = Client(session.directory / ".nashi/sessions" / session.identifier)
        try:
            for phase, dx in ((Client.BEGAN, 0), (Client.MOVED, 16),
                              (Client.MOVED, 55), (Client.ENDED, 55)):
                client.touch(phase, 0, x + dx, y)
                client.wait_until_read()
        finally:
            client.close()

    def check_picture(self, session, nodes):
        image = session.directory / "thumbs.png"
        session.command("screenshot", "-o", str(image))
        pixel = png_pixels(image.read_bytes())

        def rgb(x, y):
            return pixel(round(x * 3), round(y * 3))[:3]

        for node in nodes:
            thumb = node["children"][-1]
            x, y, width, height = thumb["frame"]
            left, top = node["rootFrame"][:2]
            center = left + x + width / 2
            bottom = top + y + height
            with self.subTest(control=node["class"], position=(center, bottom)):
                self.assertEqual(rgb(center, bottom - height / 2), (255, 255, 255))
                if node["class"] == "UISlider":
                    # A shadow separates a white thumb from a white row. Dark backgrounds
                    # can reach black, so compare against the track through the side shadow too.
                    near = sum(rgb(center, bottom + 1))
                    far = sum(rgb(center, bottom + 7))
                    if far > 0:
                        self.assertLess(near, far)
                    else:
                        side = left + x
                        if x < 5:
                            side = left + x + width
                            direction = 1
                        else:
                            direction = -1
                        self.assertLess(sum(rgb(side + direction, bottom - 12)),
                                        sum(rgb(side + 7 * direction, bottom - 12)))

    def test_slider_and_toggle_thumbs_in_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-slider-thumb-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source)
            session = Session(self, scratch, source)
            session.command("build", source)
            for dark in (False, True):
                for place, button in (("stack", None), ("list", 131), ("form", 201), ("sheet", 271)):
                    with self.subTest(dark=dark, place=place), session:
                        tree = session.settled()
                        if dark:
                            session.command("tap", "341,85")
                            tree = session.settled(unlike=tree)
                        stack = self.row_controls(tree, False)
                        if button is None:
                            self.check_picture(session, stack)
                        stack_frame = stack[0]["rootFrame"]
                        left, top = stack_frame[:2]
                        x, y, width, height = stack[0]["children"][-1]["frame"]
                        start_x, start_y = left + x + width / 2, top + y + height / 2
                        self.drag(session, start_x, start_y)
                        tree = session.settled()
                        dragged = self.row_controls(tree, False)[0]["children"][-1]["frame"][0]
                        self.assertGreater(dragged, x)

                        # Every presentation reads the value set by the standalone slider's drag.
                        if button is not None:
                            session.command("tap", f"{button},85")
                            tree = session.settled(unlike=tree)
                        nodes = self.row_controls(tree, place == "sheet")
                        if button is not None:
                            self.assertNotEqual(nodes[0]["rootFrame"], stack_frame)
                        frames = [node["children"][-1]["frame"] for node in nodes]
                        self.assertEqual(frames[0][0], dragged)
                        self.assertEqual(frames[1][0], 0)
                        self.assertEqual(frames[2][0] + frames[2][2], nodes[2]["frame"][2])
                        self.check_picture(session, nodes)


if __name__ == "__main__":
    unittest.main()
