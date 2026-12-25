#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Reads the texts of Tests/TextContentsApp under a session's client against the oracle's recording."""
import json
import re
import shutil
import tempfile
import time
import unittest
from pathlib import Path

from test_accessibility_modifiers import Session, listed

APP = Path(__file__).resolve().parents[1] / "TextContentsApp"

# Labels that count from the launch: what the target may read for the recorded one.
CLOCKED = {"2 hr, 23 min": r"2 hr, 2[23] min", "2:23:37": r"2:2[23]:\d\d"}


class TextContentsAppTests(unittest.TestCase):
    def test_texts_match_the_recording(self):
        recorded = json.loads((APP / "recorded-trees.json").read_text())["steps"][0]["tree"]
        with tempfile.TemporaryDirectory(prefix="nashi-text-contents-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
            session = Session(self, scratch, source, "--arg=-AppleLocale", "--arg=en_US")
            session.command("build", source)
            with session:
                # The timer changes each second, so the tree never settles. The first reading brings the client.
                for _ in range(10):
                    elements = listed(json.loads(session.command("tree")))
                    if elements:
                        break
                    time.sleep(0.5)
        expected = listed(recorded)
        self.assertEqual(len(elements), len(expected), elements)
        for index, (mine, theirs) in enumerate(zip(elements, expected)):
            with self.subTest(element=index):
                if theirs["label"] in CLOCKED:
                    self.assertRegex(mine["label"], "^" + CLOCKED[theirs["label"]] + "$")
                else:
                    self.assertEqual(mine["label"], theirs["label"])
                self.assertEqual((mine["value"], mine["traits"]), (theirs["value"], theirs["traits"]))
                # Widths follow the fonts: centres, tops and heights are compared.
                x, y, width, height = mine["frame"]
                left, top, wide, high = theirs["frame"]
                self.assertAlmostEqual(x + width / 2, left + wide / 2, delta=1.5)
                self.assertAlmostEqual(y, top, delta=0.7)
                self.assertAlmostEqual(height, high, delta=0.7)


if __name__ == "__main__":
    unittest.main()
