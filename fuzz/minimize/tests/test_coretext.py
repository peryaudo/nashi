# SPDX-License-Identifier: Apache-2.0
"""The comparison of CoreText's cases, whose records are text measurements (PROMPT.md §7.3)."""
import os
import sys
import unittest

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import fuzzlib  # noqa: E402


def ok(value):
    return {"status": "ok", "record": {"kind": "value", "value": value}}


class TextComparisonTests(unittest.TestCase):
    def test_a_width_or_height_of_a_coretext_case_may_differ_by_half_a_point(self):
        for key in ("width", "height"):
            mac = ok([{"op": "line", "value": {key: 10.0}}])
            self.assertEqual(fuzzlib.differences(mac, ok([{"op": "line", "value": {key: 10.5}}]), "CoreText"), [])
            self.assertNotEqual(fuzzlib.differences(mac, ok([{"op": "line", "value": {key: 10.6}}]), "CoreText"), [])
            self.assertNotEqual(fuzzlib.differences(mac, ok([{"op": "line", "value": {key: 10.5}}]), "CoreGraphics"), [])
            self.assertNotEqual(fuzzlib.differences(mac, ok([{"op": "line", "value": {key: 10.5}}])), [])

    def test_everything_else_of_a_coretext_case_is_compared_as_a_value(self):
        for first, second in (({"ascent": 10.0}, {"ascent": 10.001}), ({"range": [0, 3]}, {"range": [0, 4]}),
                              ({"lines": [{}]}, {"lines": [{}, {}]}), ({"offsets": [[1.5, 1.5]]}, {"offsets": [[1.6, 1.5]]})):
            with self.subTest(first=first):
                self.assertNotEqual(fuzzlib.differences(ok(first), ok(second), "CoreText"), [])

    def test_the_findings_of_a_batch_take_the_rule_of_its_module(self):
        cases = [{"id": "a", "ops": []}]
        mac, linux = {"a": ok({"width": 10.0})}, {"a": ok({"width": 10.4})}
        self.assertEqual(fuzzlib.judge(cases, linux, mac, "CoreText")[0]["result"], "same")
        self.assertEqual(fuzzlib.judge(cases, linux, mac, "CoreGraphics")[0]["result"], "diff")


if __name__ == "__main__":
    unittest.main()
