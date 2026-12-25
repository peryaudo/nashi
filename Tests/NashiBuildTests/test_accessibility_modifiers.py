#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Drives the SwiftUI accessibility modifiers on the Nashi target under a session's client."""
import json
import os
import runpy
import shutil
import signal
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parents[1]
APP = REPOSITORY / "Tests/AccessibilityModifiersApp"
HANG_LIMIT = 600

# Page 1 has no modifier, so the target lists nothing on it; page 3 is made of representable views,
# which the target does not declare.
PAGES = [2] + list(range(4, 31))

# What the target reads in place of the recording, by page and element:
# the representable view it lacks, the symbol image it lacks, and markdown a `Text` keeps.
DIFFERENCES = {
    (6, 13): (None, None, 4),
    (9, 8): ("**markdown**", None, 64),
    (16, 10): (None, None, 0),
}

# The title the recording's navigation bar lists, by page and element; the target's bar lists none.
NAVIGATION_TITLES = {(25, 8), (30, 4)}

# How much lower, in points, the target puts an element: its List gives a toggle's row 6 points more.
ROW_SHIFTS = {(26, index): 6 for index in range(4, 12)}
ROW_SHIFTS[(26, 3)] = 3
# Its slider's row is placed lower again in the row.
ROW_SHIFTS[(26, 9)] = 31 / 3
ROW_HEIGHTS = {(26, 3): 6}

# Elements whose frame holds the stand-in image, 20 points square, where the recording has a symbol's.
IMAGES = {(2, 3), (6, 12), (6, 13), (15, 5), (23, 5), (24, 9)}


def listed(node):
    own = list(node.get("accessibilityElements", []))
    return own + [element for child in node["children"] for element in listed(child)]


def controls(node):
    own = []
    if node["class"] in ("UISwitch", "UISlider") and "accessibility" in node:
        entry = node["accessibility"]
        own.append((node["class"], entry["label"], entry["value"], entry["traits"]))
    return own + [entry for child in node["children"] for entry in controls(child)]


class Session:
    def __init__(self, case, directory, *run):
        self.case = case
        self.directory = Path(directory)
        pin = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))["run_environment"]
        self.environment = pin({"timezone": "UTC"})
        self.run = run

    def command(self, *args):
        result = subprocess.run([REPOSITORY / "nashi", *args], cwd=self.directory, env=self.environment,
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        self.case.assertEqual(result.returncode, 0, result.stderr + self.log())
        return result.stdout

    def log(self):
        logs = sorted(self.directory.glob(".nashi/sessions/*/output.log"))
        return logs[-1].read_text()[-4000:] if logs else ""

    def __enter__(self):
        session = json.loads(self.command("run", *self.run, "--json"))["session"]
        self.pid = int((self.directory / ".nashi/sessions" / session / "pid").read_text())
        return self

    def __exit__(self, *_):
        try:
            os.kill(self.pid, signal.SIGTERM)
        except ProcessLookupError:
            pass

    def ended(self):
        """The log of the process, which the client's arrival ends."""
        deadline = time.monotonic() + HANG_LIMIT
        while time.monotonic() < deadline:
            result = subprocess.run([REPOSITORY / "nashi", "tree"], cwd=self.directory, env=self.environment,
                                    capture_output=True, text=True, timeout=HANG_LIMIT)
            if result.returncode != 0:
                return result.stderr + self.log()
            time.sleep(0.5)
        self.case.fail("the process did not end" + self.log())

    def settled(self, unlike=None):
        """The tree once two readings half a second apart agree, twice over, and it is not `unlike`.

        The first agreement of a session brings the client and answers with the screen without it.
        """
        previous, agreements = None, 0
        deadline = time.monotonic() + HANG_LIMIT
        while time.monotonic() < deadline:
            tree = json.loads(self.command("tree"))
            if tree == previous:
                agreements += 1
                if agreements >= 2 and tree != unlike:
                    return tree
                previous = None
            else:
                previous = tree
            time.sleep(0.5)
        self.case.fail("the tree never settled, or never changed" + self.log())


class AccessibilityModifierTests(unittest.TestCase):
    def test_elements_match_the_recording(self):
        recorded = {step["id"]: step["tree"]
                    for step in json.loads((APP / "recorded-trees.json").read_text())["steps"]}
        with tempfile.TemporaryDirectory(prefix="nashi-accessibility-modifiers-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
            session = Session(self, scratch, source, "--arg=-skip", "--arg=3", "--arg=-AppleLocale", "--arg=en_US")
            session.command("build", source)
            with session:
                previous = session.settled()
                for number in PAGES:
                    # The button at the top shows the next page.
                    session.command("tap", "201,84")
                    tree = session.settled(unlike=previous)
                    self.assertNotEqual(tree, previous, "page %d did not appear" % number)
                    previous = tree
                    with self.subTest(page=number):
                        self.compare(number, tree, recorded["page%d" % number])

    def compare(self, number, tree, oracle):
        actual = listed(tree)
        expected = [element for index, element in enumerate(listed(oracle))
                    if (number, index) not in NAVIGATION_TITLES]
        # The recording's navigation content has a hosting view of its own, listed after the picker; the
        # target's has none, so it comes before.
        if number == 30:
            expected.insert(1, expected.pop(3))
        self.assertEqual(len(actual), len(expected), actual)
        for index, (mine, theirs) in enumerate(zip(actual, expected)):
            read = (theirs["label"], theirs["value"], theirs["traits"])
            read = DIFFERENCES.get((number, index), read)
            self.assertEqual((mine["label"], mine["value"], mine["traits"]), read, "element %d" % index)
            # Widths follow the fonts and the stand-in image: centres, tops and heights are compared.
            x, y, width, height = mine["frame"]
            left, top, wide, high = theirs["frame"]
            # The second of two texts side by side also moves by the difference in the first one's width.
            across = 2 if (number, index) == (26, 6) else 1.5
            self.assertAlmostEqual(x + width / 2, left + wide / 2, delta=across, msg="element %d" % index)
            slack = 2.5 if (number, index) in IMAGES else 0.7
            self.assertAlmostEqual(y + height / 2 - ROW_SHIFTS.get((number, index), 0), top + high / 2,
                                   delta=slack, msg="element %d" % index)
            self.assertAlmostEqual(height - ROW_HEIGHTS.get((number, index), 0), high, delta=slack,
                                   msg="element %d" % index)
        self.assertEqual(sorted(controls(tree), key=repr), sorted(controls(oracle), key=repr))

    def test_a_switch_that_is_enabled_again_loses_the_trait(self):
        with tempfile.TemporaryDirectory(prefix="nashi-accessibility-toggle-") as scratch:
            executable = self.compile("SwiftUIAccessibilityToggle.swift", scratch)
            session = Session(self, scratch, "accessibility-toggle")
            session.command("install", "accessibility-toggle", executable)
            with session:
                disabled = controls(session.settled())
                self.assertEqual(disabled, [("UISwitch", None, "1", (1 << 53) + 1 + 256)])
                session.command("tap", self.unlock(session))
                self.assertEqual(controls(session.settled()), [("UISwitch", None, "1", (1 << 53) + 1)])

    def compile(self, source, scratch):
        executable = Path(scratch) / "app"
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        compiled = subprocess.run(
            [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6", "-parse-as-library",
             *flags["swiftc_flags"], str(HERE / source), *flags["link_flags"], "-o", str(executable)],
            capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(compiled.returncode, 0, compiled.stderr)
        return executable

    def test_writes_that_miss_a_lists_rows_end_the_process(self):
        with tempfile.TemporaryDirectory(prefix="nashi-accessibility-rows-") as scratch:
            executable = self.compile("SwiftUIAccessibilityListRows.swift", scratch)
            for case, member in (("section", "View.accessibilityHidden(_:)"),
                                 ("each", "View.accessibilityLabel(_:)"),
                                 ("group", "View.accessibilityValue(_:)")):
                with self.subTest(case=case):
                    session = Session(self, scratch, "accessibility-rows", "--arg=" + case)
                    session.command("install", "accessibility-rows", executable)
                    with session:
                        self.assertIn(member + " on the rows of a List", session.ended())
            with self.subTest(case="identified"):
                session = Session(self, scratch, "accessibility-rows", "--arg=identified")
                with session:
                    labels = [element["label"] for element in listed(session.settled())]
                    self.assertEqual(sorted(labels, key=str), [None, "first", "inside", "second"])

    def unlock(self, session):
        # The button's label is drawn text without a view, so the tap goes above the switch.
        def switch(node):
            if node["class"] == "UISwitch":
                return node["rootFrame"]
            return next((found for child in node["children"] if (found := switch(child))), None)

        x, y, width, height = switch(session.settled())
        return "201,%d" % round(y - 30)


if __name__ == "__main__":
    unittest.main()
