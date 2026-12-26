#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The controls of a form's rows stand in their cells, leave with them and come back (Tests/ControlsInRowsApp)."""
import json
import shutil
import tempfile
import unittest
from collections import Counter
from pathlib import Path

from test_accessibility_modifiers import Session

APP = Path(__file__).resolve().parents[1] / "ControlsInRowsApp"
# The image views are the two ProgressViews' spinners, told from a switch's by their size.
CONTROLS = {"UITextField": 4, "UISwitch": 2, "UISlider": 2, "UISegmentedControl": 2, "UIImageView": 2}
SPINNER = [20, 20]
# A row of the form in this window, and no view around it.
ROW_WIDTH, ROW_LIMIT = 370, 70


def placed(node, origin=(0, 0), ancestors=()):
    """Every control with its frame in the window and, for each view around it, its size and whether it is hidden."""
    x, y = origin[0] + node["frame"][0], origin[1] + node["frame"][1]
    if node["class"] in CONTROLS and (node["class"] != "UIImageView" or node["frame"][2:] == SPINNER):
        yield node, (x, y), ancestors
        return
    inside = ancestors + ((node["frame"][2], node["frame"][3], node["isHidden"]),)
    for child in node["children"]:
        yield from placed(child, (x - node["bounds"][0], y - node["bounds"][1]), inside)


class ControlsInRowsTests(unittest.TestCase):
    def compare(self, tree, step):
        """Each control's frame and hidden flags against the oracle's recording of the step.

        A width beside a text follows the substitute font's advances, by up to a point.
        """
        recorded = {s["id"]: s["tree"] for s in json.loads((APP / "recorded-trees.json").read_text())["steps"]}
        mine, theirs = list(placed(tree)), list(placed(recorded[step]))
        self.assertEqual([node["class"] for node, _, _ in mine], [node["class"] for node, _, _ in theirs], step)
        for (node, (x, y), ancestors), (wanted, (left, top), around) in zip(mine, theirs):
            about = (step, node["class"], x, y)
            self.assertAlmostEqual(x, left, delta=1.0, msg=about)
            self.assertAlmostEqual(node["frame"][2], wanted["frame"][2], delta=1.0, msg=about)
            self.assertAlmostEqual(y, top, delta=0.5, msg=about)
            self.assertAlmostEqual(node["frame"][3], wanted["frame"][3], delta=0.5, msg=about)
            self.assertEqual(any(a[2] for a in ancestors), any(a[2] for a in around), about)

    def test_controls_stay_in_their_cells_across_a_scroll_with_focus_and_value(self):
        with tempfile.TemporaryDirectory(prefix="nashi-controls-in-rows-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
            session = Session(self, scratch, source)
            session.command("build", source)
            with session:
                previous = session.settled()
                # "go" of the form, then of the plain list, to the form below the buttons.
                session.command("tap", "40,123")
                plain = session.settled(unlike=previous)
                # A plain list's row is no higher for a slider than for a line of text.
                rows = [next(a for a in reversed(ancestors) if a[0] == 402 and a[1] < ROW_LIMIT)
                        for node, _, ancestors in placed(plain) if node["class"] == "UISlider"]
                self.assertEqual([row[1] for row in rows], [52, 52])
                self.compare(plain, "list")
                session.command("tap", "24,88")
                previous = session.settled(unlike=plain)
                self.compare(previous, "lower-form")
                # The first field, then the first switch.
                session.command("tap", "201,167")
                session.settled()
                session.command("type", "Ada")
                previous = session.settled(unlike=previous)
                session.command("tap", "332,219")
                shown = session.settled(unlike=previous)
                self.check(shown, hidden=False, name="Ada", switches=["1", "1"])
                session.command("tap", "101,84")  # down
                gone = session.settled(unlike=shown)
                self.check(gone, hidden=True, name="Ada", switches=["1", "1"])
                self.compare(gone, "form-down")
                # The field out of sight still has the focus.
                session.command("type", "m")
                typed = session.settled(unlike=gone)
                self.check(typed, hidden=True, name="Adam", switches=["1", "1"])
                session.command("tap", "201,84")  # up
                back = session.settled(unlike=typed)
                self.check(back, hidden=False, name="Adam", switches=["1", "1"])
                self.compare(back, "form-up")

    def check(self, tree, hidden, name, switches):
        found = list(placed(tree))
        self.assertEqual(Counter(node["class"] for node, _, _ in found), Counter(CONTROLS))
        for node, (x, y), ancestors in found:
            cells = [a for a in ancestors if a[0] == ROW_WIDTH and a[1] < ROW_LIMIT]
            self.assertTrue(cells, (node["class"], x, y))
            # The cell of the field with the focus, the first, stays shown out of sight.
            focused = node["class"] == "UITextField" and node["accessibility"]["value"] == name
            self.assertEqual(any(a[2] for a in ancestors), hidden and not focused, (node["class"], x, y))
            self.assertEqual(y < 0, hidden, (node["class"], x, y))
        values = {kind: [node["accessibility"]["value"] for node, _, _ in found if node["class"] == kind]
                  for kind in ("UITextField", "UISwitch")}
        self.assertEqual(values["UITextField"][0], name)
        self.assertEqual(values["UISwitch"], switches)


if __name__ == "__main__":
    unittest.main()
