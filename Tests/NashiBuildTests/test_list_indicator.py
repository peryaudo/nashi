#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""A list's indicator across a turn and a cover that turns the screen (Tests/ListIndicatorApp)."""
import shutil
import tempfile
import unittest
from pathlib import Path

from test_accessibility_modifiers import Session

APP = Path(__file__).resolve().parents[1] / "ListIndicatorApp"


def indicators(node, viewport=None, parent=None):
    """The frame on the screen of every indicator: a view 3 points wide around its rounded mark."""
    marks = node["children"]
    if (viewport is None or parent == viewport) and (
        node["frame"][2] == 3 and len(marks) == 1 and marks[0]["layer"]["cornerRadius"] == 1.5
    ):
        yield node["rootFrame"]
    for child in marks:
        yield from indicators(child, viewport, node["rootFrame"])


class ListIndicatorTests(unittest.TestCase):
    def check(self, tree, expected, viewport=None):
        found = list(indicators(tree, viewport))
        self.assertEqual(len(found), len(expected), found)
        for frame, wanted in zip(found, expected):
            for value, target in zip(frame, wanted):
                if target is not None:
                    self.assertAlmostEqual(value, target, delta=0.34, msg=(found, expected))

    def tap(self, session, point, previous):
        session.command("tap", point)
        tree = session.settled()
        self.assertNotEqual(list(indicators(tree)), list(indicators(previous)), point)
        return tree

    def test_the_indicator_follows_a_turn_and_a_cover_that_turns_the_screen(self):
        with tempfile.TemporaryDirectory(prefix="nashi-list-indicator-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
            session = Session(self, scratch, source)
            session.command("build", source)
            # ListIndicatorApp/recorded-trees.json, steps turn and turn-back, in window coordinates.
            landscape = [868, 65, 3, 63.333]
            returned = [396, 113, 3, 328.333]
            with session:
                upright = session.settled()
                self.check(upright, [[396, 781, 3, 7]])
                turned = self.tap(session, "313,79", upright)  # Turn Landscape
                self.check(turned, [landscape])
                back = self.tap(session, "737,17", turned)  # Turn Portrait
                self.check(back, [returned])
                covered = self.tap(session, "197,79", back)  # Cover
                self.check(covered, [landscape], viewport=covered["rootFrame"])
                closed = self.tap(session, "437,10", covered)  # Close
                self.check(closed, [returned])

                # The recording prints content-space frames; add the scroll origin
                # with its offset removed to compare against these window-space frames.
                steps = [
                    ("form", "201,813", [396, 781, 3, 7]),
                    # The landscape Form length is the measured-content gap in the List gaps memo.
                    ("form-turn", "313,79", [868, 81, 3, None]),
                    ("form-back", "737,17", [396, 119, 3, 328.667]),
                    ("scroll", "273,813", [396, 65, 3, 426]),
                    ("scroll-turn", "313,79", [868, 65, 3, 77.333]),
                ]
                previous = closed
                for step, point, expected in steps:
                    with self.subTest(step=step):
                        previous = self.tap(session, point, previous)
                        self.check(previous, [expected])


if __name__ == "__main__":
    unittest.main()
