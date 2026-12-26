#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Drives the elements of list rows, colors and shapes on the Nashi target under a session's client."""
import json
import shutil
import tempfile
import unittest
from pathlib import Path

from test_accessibility_modifiers import REPOSITORY, Session

APP = REPOSITORY / "Tests/ElementsOfRowsApp"
PAGES = range(1, 17)

# A list cell is no higher than this; the views that list a screen's elements are higher.
ROW_HEIGHT = 62

# How far off, in points, a centre across may be, by page, list and element: the second of two texts side
# by side moves with the first one's width, which follows the fonts, and so does a group of texts.
ACROSS = {(page, 1, 2): 3.5 for page in range(5, 11)}
# On page 16 a slider follows the text before it.
ACROSS.update({(15, 2, 0): 2.5, (15, 4, 2): 4, (15, 5, 2): 4, (16, 1, 1): 2})

# Elements the target draws with stand-in symbols, a couple of points larger.
SYMBOLS = {(page, 5, element) for page in range(5, 11) for element in (0, 2)}

# How much lower, in points, the target puts an element of page 16: a list row holding a slider is 9 points
# higher than the recording's, and the slider stands 13/3 lower in it.
SHIFTS = {(16, 1, 0): 4.5, (16, 1, 1): 13 / 3, (16, 9, 0): 13 + 1 / 3}
SHIFTS.update({(16, row, element): 9 for row in range(2, 9) for element in (0, 1)})
SHIFTS.update({(16, row, element): 18 for row in range(10, 13) for element in (0, 1)})


def visible(node):
    if not node.get("isHidden"):
        yield node
        for child in node["children"]:
            yield from visible(child)


def lists(tree):
    """The elements of the screen, then those of each list cell from the top down."""
    screen, rows = [], []
    for node in visible(tree):
        entries = node.get("accessibilityElements")
        if not entries or node["class"] == "UISegmentedControl":
            continue
        frame = node.get("rootFrame") or node["frame"]
        if frame[3] > ROW_HEIGHT:
            screen += entries
        else:
            rows.append((frame[1], entries))
    return [screen] + [entries for _, entries in sorted(rows, key=lambda row: row[0])]


class ElementsOfRowsTests(unittest.TestCase):
    def test_elements_match_the_recording(self):
        recorded = {step["id"]: step["tree"]
                    for step in json.loads((APP / "recorded-trees.json").read_text())["steps"]}
        with tempfile.TemporaryDirectory(prefix="nashi-accessibility-rows-pages-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
            session = Session(self, scratch, source, "--arg=-AppleLocale", "--arg=en_US")
            session.command("build", source)
            with session:
                tree = session.settled()
                for number in PAGES:
                    if number > 1:
                        # The button at the top shows the next page.
                        session.command("tap", "201,84")
                        previous, tree = tree, session.settled(unlike=tree)
                        self.assertNotEqual(tree, previous, "page %d did not appear" % number)
                    with self.subTest(page=number):
                        self.compare(number, tree, recorded["page%d" % number])

    def compare(self, number, tree, oracle):
        actual, expected = lists(tree), lists(oracle)
        self.assertEqual([len(entries) for entries in actual], [len(entries) for entries in expected], actual)
        for group, (mine, theirs) in enumerate(zip(actual, expected)):
            for index, (element, record) in enumerate(zip(mine, theirs)):
                where = "list %d element %d %r" % (group, index, record["label"])
                self.assertEqual((element["label"], element["value"], element["traits"]),
                                 (record["label"], record["value"], record["traits"]), where)
                x, y, width, height = element["frame"]
                left, top, wide, high = record["frame"]
                key = (number, group, index)
                slack = 2.5 if key in SYMBOLS else 0.7
                # Widths follow the fonts and the stand-in symbols: centres, tops and heights are compared.
                self.assertAlmostEqual(x + width / 2, left + wide / 2, delta=ACROSS.get(key, 1.5), msg=where)
                self.assertAlmostEqual(y + height / 2 - SHIFTS.get(key, 0), top + high / 2, delta=slack, msg=where)
                self.assertAlmostEqual(height, high, delta=slack, msg=where)

if __name__ == "__main__":
    unittest.main()
