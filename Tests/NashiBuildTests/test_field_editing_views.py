#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Exercise the public editing descendants through the session's keyboard."""
import json
import shutil
import tempfile
import unittest
from pathlib import Path

from test_accessibility_modifiers import Session, listed

APP = Path(__file__).resolve().parents[1] / "TextFieldsApp"


def descendants(node, hidden=False):
    for child in node["children"]:
        yield child, hidden or child["isHidden"]
        yield from descendants(child, hidden or child["isHidden"])


def mail(tree):
    return [node for node, _ in descendants(tree) if node["class"] == "UITextField"][2]


def parts(field):
    return [(node, hidden) for node, hidden in descendants(field) if node["class"] == "UIView"]


class FieldEditingViewsTests(unittest.TestCase):
    def compare_parts(self, actual, expected):
        self.assertEqual(len(actual), len(expected))
        for (node, hidden), (recorded, recorded_hidden) in zip(actual, expected):
            self.assertEqual(hidden, recorded_hidden)
            self.assertEqual(node["isHidden"], recorded["isHidden"])
            self.assertEqual(node["layer"]["cornerRadius"], recorded["layer"]["cornerRadius"])
            self.assertEqual(node["frame"][2], recorded["frame"][2])
            self.assertAlmostEqual(node["frame"][3], recorded["frame"][3], delta=1)
            color = node.get("backgroundColor")
            if color is not None:
                color = [round(channel, 6) for channel in color]
            self.assertEqual(color, recorded.get("backgroundColor"))

    def test_done_keeps_the_editing_views_and_hides_the_caret(self):
        recorded = {step["id"]: step["tree"]
                    for step in json.loads((APP / "recorded-trees.json").read_text())["steps"]}
        with tempfile.TemporaryDirectory(prefix="nashi-field-editing-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(APP / "src", source, ignore=shutil.ignore_patterns(".build"))
            session = Session(self, scratch, source)
            session.command("build", source)
            with session:
                before = session.settled()
                self.assertEqual(parts(mail(before)), [])
                session.command("tap", "201,182")
                session.command("type", "a@b.co")
                typed = session.settled(unlike=before)
                typed_field = mail(typed)
                self.assertEqual(typed_field["accessibility"]["value"], "a@b.co")
                self.compare_parts(parts(typed_field), parts(mail(recorded["type-mail"])))
                session.command("type", "\n")
                submitted = session.settled(unlike=typed)
                labels = [element["label"] for element in listed(submitted)]
                self.assertIn("submits mail", labels)
                submitted_field = mail(submitted)
                self.assertEqual(submitted_field["accessibility"]["value"], "a@b.co")
                self.compare_parts(parts(submitted_field), parts(mail(recorded["return-mail"])))
                self.assertEqual([node["frame"] for node, _ in parts(typed_field)],
                                 [node["frame"] for node, _ in parts(submitted_field)])


if __name__ == "__main__":
    unittest.main()
