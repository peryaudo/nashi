#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Reads the texts of Tests/TextContentsApp under a session's client against the oracle's recording."""
import json
import re
import shutil
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

from test_accessibility_modifiers import REPOSITORY, Session, listed

APP = Path(__file__).resolve().parents[1] / "TextContentsApp"

# Labels that count from the launch: what the target may read for the recorded one.
CLOCKED = {"2 hr, 23 min": r"2 hr, 2[23] min", "2:23:37": r"2:2[23]:\d\d"}


# A specifier in a link's destination takes its argument though nothing shows it, and a gradient on one
# part of a text has no drawing.
PARTS = """// SPDX-License-Identifier: Apache-2.0
import SwiftUI

@main
struct TextContentsApp: App {
    var body: some Scene {
        WindowGroup {
            if ProcessInfo.processInfo.arguments.contains("-gradient") {
                Text("a").foregroundStyle(LinearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom))
                    + Text("b")
            } else {
                VStack {
                    Text("[open](https://example.com/\\(1)) item \\(2)")
                    Text("100% [all](https://example.com/\\(3)/\\(4)) of \\(5)%")
                }
            }
        }
    }
}
"""


def parts_app(scratch):
    source = Path(scratch) / "src"
    shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
    (source / "Sources/TextContents/TextContentsApp.swift").write_text("import Foundation\n" + PARTS)
    return source


def labels(session):
    """The elements once any are listed. The first reading of a session brings the client."""
    for _ in range(10):
        elements = listed(json.loads(session.command("tree")))
        if elements:
            return elements
        time.sleep(0.5)
    return []


class TextContentsAppTests(unittest.TestCase):
    def test_a_specifier_in_a_link_destination_takes_its_argument(self):
        with tempfile.TemporaryDirectory(prefix="nashi-text-contents-") as scratch:
            source = parts_app(scratch)
            session = Session(self, scratch, source, "--arg=-AppleLocale", "--arg=en_US")
            session.command("build", source)
            with session:
                elements = labels(session)
        self.assertEqual([element["label"] for element in elements], ["open item 2", "100% all of 5%"])

    def test_a_gradient_on_part_of_a_text_traps(self):
        with tempfile.TemporaryDirectory(prefix="nashi-text-contents-") as scratch:
            source = parts_app(scratch)
            session = Session(self, scratch, source, "--arg=-gradient")
            session.command("build", source)
            started = subprocess.run([REPOSITORY / "nashi", "run", *session.run, "--json"], cwd=session.directory,
                                     env=session.environment, capture_output=True, text=True, timeout=600)
            output = started.stderr
            if started.returncode == 0:
                output += session.ended()
        self.assertIn("Text.foregroundStyle(_:) with a gradient on part of a text", output)

    def test_texts_match_the_recording(self):
        recorded = json.loads((APP / "recorded-trees.json").read_text())["steps"][0]["tree"]
        with tempfile.TemporaryDirectory(prefix="nashi-text-contents-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
            session = Session(self, scratch, source, "--arg=-AppleLocale", "--arg=en_US")
            session.command("build", source)
            with session:
                # The timer changes each second, so the tree never settles. The first reading brings the client.
                elements = labels(session)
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
