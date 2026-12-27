#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""A list's indicator across a turn and a cover that turns the screen (Tests/ListIndicatorApp)."""
import shutil
import tempfile
import unittest
from pathlib import Path

from test_accessibility_modifiers import Session

APP = Path(__file__).resolve().parents[1] / "ListIndicatorApp"


def indicators(node):
    """The frame on the screen of every indicator: a view 3 points wide around its rounded mark."""
    marks = node["children"]
    if node["frame"][2] == 3 and len(marks) == 1 and marks[0]["layer"]["cornerRadius"] == 1.5:
        yield node["rootFrame"]
    for child in marks:
        yield from indicators(child)


class ListIndicatorTests(unittest.TestCase):
    def check(self, tree, expected):
        found = list(indicators(tree))
        self.assertEqual(len(found), len(expected), found)
        for frame, wanted in zip(found, expected):
            for value, target in zip(frame, wanted):
                self.assertAlmostEqual(value, target, delta=0.34, msg=(found, expected))

    def test_the_indicator_follows_a_turn_and_a_cover_that_turns_the_screen(self):
        with tempfile.TemporaryDirectory(prefix="nashi-list-indicator-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
            session = Session(self, scratch, source)
            session.command("build", source)
            # The list at its top: seven points above the tab bar before it moves; the track's share of
            # the content afterwards (SwiftUI/List memo, "The vertical indicator in bars and after turns").
            landscape = [868, 65, 3, 63.333]
            returned = [396, 113, 3, 328.333]
            with session:
                upright = session.settled()
                self.check(upright, [[396, 781, 3, 7]])
                session.command("set", "orientation", "landscape")
                turned = session.settled(unlike=upright)
                self.check(turned, [landscape])
                session.command("set", "orientation", "portrait")
                back = session.settled(unlike=turned)
                self.check(back, [returned])
                session.command("tap", "201,82")  # Cover
                covered = session.settled(unlike=back)
                # The list behind keeps its place in the tree; the cover's scroll view has not moved.
                self.check(covered, [landscape, [868, 330, 3, 7]])
                session.command("tap", "437,10")  # Close
                closed = session.settled(unlike=covered)
                self.check(closed, [returned])


if __name__ == "__main__":
    unittest.main()
