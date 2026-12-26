#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Holds the frames of Tests/SqueezedStacksApp to the oracle's recording, with and without the keyboard."""
import json
import shutil
import tempfile
import unittest
from pathlib import Path

from test_accessibility_modifiers import Session, listed

APP = Path(__file__).resolve().parents[1] / "SqueezedStacksApp"


class SqueezedStacksAppTests(unittest.TestCase):
    def test_frames_match_the_recording_with_and_without_the_keyboard(self):
        steps = json.loads((APP / "scenario.json").read_text())["steps"]
        recorded = {step["id"]: listed(step["tree"])
                    for step in json.loads((APP / "recorded-trees.json").read_text())["steps"]}
        self.assertEqual([step["id"] for step in steps], ["launch", "focus", "dismiss"])
        with tempfile.TemporaryDirectory(prefix="nashi-squeezed-stacks-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
            session = Session(self, scratch, source)
            session.command("build", source)
            with session:
                tree = None
                for step in steps:
                    if step["action"] == "tap":
                        screen = tree["frame"]
                        x, y = step["point"]
                        session.command("tap", f"{x * screen[2]},{y * screen[3]}")
                    tree = session.settled(unlike=tree)
                    with self.subTest(step=step["id"]):
                        self.compare(listed(tree), recorded[step["id"]])

    def compare(self, actual, expected):
        """The first element is the app's list of every view's frame, to a tenth of a point."""
        def ordered(elements):
            return sorted(elements, key=lambda element: str(element["label"]))

        self.assertEqual(len(actual), len(expected), actual)
        self.assertEqual(len(expected), 7)
        for mine, theirs in zip(ordered(actual), ordered(expected)):
            self.assertEqual((mine["label"], mine["value"], mine["traits"]),
                             (theirs["label"], theirs["value"], theirs["traits"]))
            for value, wanted in zip(mine["frame"], theirs["frame"]):
                self.assertAlmostEqual(value, wanted, delta=0.7, msg=mine["label"])


if __name__ == "__main__":
    unittest.main()
