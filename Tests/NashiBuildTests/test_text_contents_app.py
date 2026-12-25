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
from test_build import png_pixels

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
            } else if ProcessInfo.processInfo.arguments.contains("-canvas") {
                Canvas { context, _ in
                    context.draw(Text("Terms & Conditions"), at: CGPoint(x: 100, y: 20))
                    print("one style drawn")
                    fflush(stdout)
                    context.draw(Text(verbatim: "a") + Text(verbatim: "b").bold(), at: CGPoint(x: 100, y: 60))
                }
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


# Modifiers on the texts and views around strings that are read as Markdown, and on parts of a text.
MODIFIERS = """// SPDX-License-Identifier: Apache-2.0
import SwiftUI

@main
struct TextContentsApp: App {
    var body: some Scene {
        WindowGroup {
            VStack {
                Text("Terms & Conditions of the long agreement").lineLimit(1).frame(width: 120)
                Text(verbatim: "T")
                Text("a_b").textCase(.uppercase)
                Text(verbatim: "A_B")
                Text(verbatim: "ab") + Text(verbatim: "cd").bold()
                Text(verbatim: "ab").kerning(10) + Text(verbatim: "cd").bold()
                Text("x \\(Text(verbatim: "yy").kerning(10))")
                Text(verbatim: "x yy")
                (Text(verbatim: "aaaa aaaa aaaa ") + Text(verbatim: "bbbb").bold()).lineLimit(1).frame(width: 100)
                Text(verbatim: "aaaa").underline(color: Color(.sRGB, red: 1, green: 0, blue: 0)) + Text(verbatim: "bb")
                Text("x \\(Text(verbatim: "yyyy").strikethrough(color: Color(.sRGB, red: 0, green: 1, blue: 0)))")
            }
        }
    }
}
"""


def parts_app(scratch, program=None):
    source = Path(scratch) / "src"
    shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
    (source / "Sources/TextContents/TextContentsApp.swift").write_text("import Foundation\n" + (program or PARTS))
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

    def test_modifiers_reach_texts_of_several_parts(self):
        with tempfile.TemporaryDirectory(prefix="nashi-text-contents-") as scratch:
            source = parts_app(scratch, MODIFIERS)
            session = Session(self, scratch, source)
            session.command("build", source)
            image = Path(scratch) / "modifiers.png"
            with session:
                frames = [element["frame"] for element in labels(session)]
                session.command("screenshot", "-o", str(image))
            pixel = png_pixels(image.read_bytes())
        self.assertEqual(len(frames), 11)
        line = frames[1][3]
        self.assertAlmostEqual(frames[0][3], line, delta=0.7)
        self.assertAlmostEqual(frames[2][2], frames[3][2], delta=0.7)
        # Ten points after each of two characters, whether the part is added or interpolated.
        self.assertAlmostEqual(frames[5][2] - frames[4][2], 20, delta=0.7)
        self.assertAlmostEqual(frames[6][2] - frames[7][2], 20, delta=0.7)
        self.assertAlmostEqual(frames[8][3], line, delta=0.7)

        def colored(frame, channel):
            left, top, width, height = (int(value * 3) for value in frame)
            return {x for y in range(top, top + height) for x in range(left, left + width)
                    if pixel(x, y)[channel] > 200 and max(pixel(x, y)[:channel] + pixel(x, y)[channel + 1:]) < 80}

        # The underline stops with its part, two thirds along; the line through starts after "x ".
        under, through = colored(frames[9], 0), colored(frames[10], 1)
        self.assertTrue(under and through)
        self.assertLess(max(under), (frames[9][0] + frames[9][2] * 0.8) * 3)
        self.assertGreater(min(through), (frames[10][0] + frames[10][2] * 0.15) * 3)

    def test_a_canvas_draws_one_style_and_traps_on_more(self):
        output = self.output_of_the_process("-canvas")
        self.assertIn("one style drawn", output)
        self.assertIn("GraphicsContext.resolve(_:) with a text of several styles", output)

    def test_a_gradient_on_part_of_a_text_traps(self):
        self.assertIn("Text.foregroundStyle(_:) with a gradient on part of a text", self.output_of_the_process("-gradient"))

    def output_of_the_process(self, argument):
        """What the app built from PARTS wrote before it ended."""
        with tempfile.TemporaryDirectory(prefix="nashi-text-contents-") as scratch:
            source = parts_app(scratch)
            session = Session(self, scratch, source, "--arg=" + argument)
            session.command("build", source)
            started = subprocess.run([REPOSITORY / "nashi", "run", *session.run, "--json"], cwd=session.directory,
                                     env=session.environment, capture_output=True, text=True, timeout=600)
            output = started.stderr
            if started.returncode == 0:
                output += session.ended()
        return output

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
