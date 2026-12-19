# SPDX-License-Identifier: Apache-2.0
import json
from pathlib import Path
import tempfile
import unittest

from compare import STRINGS, comparison, load_golden, number


class TrialTests(unittest.TestCase):
    def test_tolerance_boundary(self):
        self.assertEqual(comparison(12, 10), (2, True))
        self.assertEqual(comparison(7.99, 10)[1], False)
        self.assertEqual(comparison(105, 100), (5, True))
        self.assertEqual(comparison(94.99, 100)[1], False)
        self.assertEqual(comparison(2, 0), (2, True))

    def test_invalid_numbers(self):
        for value in (True, None, "1", float("nan"), float("inf"), -float("inf")):
            with self.subTest(value=value), self.assertRaises(ValueError):
                number(value)

    def test_nonregular_or_missing_file(self):
        with tempfile.TemporaryDirectory() as temp:
            directory = Path(temp)
            path = directory / "title.json"
            with self.assertRaisesRegex(ValueError, "expected regular golden file"):
                load_golden(directory, "title")
            path.mkdir()
            with self.assertRaisesRegex(ValueError, "expected regular golden file"):
                load_golden(directory, "title")
            path.rmdir()
            path.symlink_to(directory / "target")
            with self.assertRaisesRegex(ValueError, "expected regular golden file"):
                load_golden(directory, "title")
            path.unlink()
            import os
            os.mkfifo(path)
            with self.assertRaisesRegex(ValueError, "expected regular golden file"):
                load_golden(directory, "title")

    def test_record_contract(self):
        values = dict(pointSize=10, ascender=8, descender=-2, lineHeight=10,
                      strings=list(STRINGS), sizes=[[20, 10]] * len(STRINGS))
        records = [dict(key=k, kind="value", value=v) for k, v in values.items()]
        mock = dict(schema=1, probe="UIKit/SystemFontMetrics/title", records=records)
        with tempfile.TemporaryDirectory() as temp:
            directory = Path(temp)
            path = directory / "title.json"
            path.write_text(json.dumps(mock))
            self.assertEqual(load_golden(directory, "title"), values)
            records.append(records[0])
            path.write_text(json.dumps(mock))
            with self.assertRaisesRegex(ValueError, "duplicate"):
                load_golden(directory, "title")
            path.write_text("{")
            with self.assertRaises(json.JSONDecodeError):
                load_golden(directory, "title")


if __name__ == "__main__":
    unittest.main()
