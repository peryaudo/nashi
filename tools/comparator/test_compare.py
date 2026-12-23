# SPDX-License-Identifier: Apache-2.0
"""Tests of the comparison rules (PROMPT.md §7.3). Every tolerance is tested on both sides of its
limit, so loosening or tightening a rule makes a test fail."""
import contextlib
import copy
import io
import json
import os
import runpy
import sys
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import compare  # noqa: E402


def doc(*records):
    return compare.loads(json.dumps({"schema": 1, "records": list(records)}))


def rec(key, value, kind=None, **extra):
    record = {"key": key, "value": value}
    if kind:
        record["kind"] = kind
    record.update(extra)
    return record


def raw(text):
    """A document from JSON text, for numbers whose spelling matters."""
    return compare.loads(text)


class Base(unittest.TestCase):
    def same(self, golden, actual, **options):
        self.assertEqual(compare.compare_documents(golden, actual, **options), [])

    def differ(self, golden, actual, expect=None, **options):
        differences = compare.compare_documents(golden, actual, **options)
        self.assertTrue(differences, "the documents were judged equal")
        if expect:
            self.assertTrue(any(expect in d for d in differences), differences)
        return differences

    def value(self, golden, actual, kind=None, same=True, **extra):
        check = self.same if same else self.differ
        check(doc(rec("k", golden, kind, **extra)), doc(rec("k", actual, kind, **extra)))


class ExactValues(Base):
    def test_identical_documents_pass(self):
        value = {"a": [1, "x", True, None, {"b": 2.5}], "c": "text"}
        self.value(value, copy.deepcopy(value))

    def test_integers_are_exact(self):
        self.value(3, 3)
        self.value(3, 4, same=False)
        self.value(10 ** 18, 10 ** 18 + 1, same=False)
        self.value(9223372036854775807, 9223372036854775806, same=False)

    def test_strings_are_exact(self):
        self.value("abc", "abc")
        self.value("abc", "abd", same=False)
        self.value("abc", "abc ", same=False)
        self.value("\u00e9", "e\u0301", same=False)

    def test_booleans_are_exact_and_are_not_numbers(self):
        self.value(True, True)
        self.value(True, False, same=False)
        self.value(True, 1, same=False)
        self.value(1, True, same=False)
        self.value(0, False, same=False)
        self.value(1.0, True, same=False)

    def test_null_is_only_null(self):
        self.value(None, None)
        self.value(None, 0, same=False)
        self.value(None, "", same=False)
        self.value(None, [], same=False)
        self.value(0, None, same=False)

    def test_types_are_not_converted(self):
        self.value(1, "1", same=False)
        self.value("1.5", 1.5, same=False)
        self.value([], {}, same=False)
        self.value([1], 1, same=False)

    def test_array_length_and_order(self):
        self.value([1, 2, 3], [1, 2, 3])
        self.value([1, 2, 3], [1, 2], same=False)
        self.value([1, 2], [1, 2, 3], same=False)
        self.value([1, 2, 3], [3, 2, 1], same=False)
        self.value([], [0], same=False)

    def test_object_keys(self):
        self.value({"a": 1, "b": 2}, {"b": 2, "a": 1})
        self.value({"a": 1, "b": 2}, {"a": 1}, same=False)
        self.value({"a": 1}, {"a": 1, "b": 2}, same=False)
        self.value({"a": 1}, {"A": 1}, same=False)

    def test_class_names_are_exact(self):
        self.value({"class": "UILabel"}, {"class": "UIlabel"}, same=False)

    def test_a_difference_names_its_location(self):
        differences = self.differ(doc(rec("k", {"a": [1, {"b": 2}]})), doc(rec("k", {"a": [1, {"b": 3}]})))
        self.assertEqual(differences, ['records[0] "k".value.a[1].b: expected 2, got 3'])


class FloatingPoint(Base):
    def pair(self, golden, actual, same):
        check = self.same if same else self.differ
        template = '{"schema": 1, "records": [{"key": "k", "value": %s}]}'
        check(raw(template % golden), raw(template % actual))

    def test_absolute_tolerance(self):
        self.pair("0.5", "0.500001", True)
        self.pair("0.5", "0.499999", True)
        self.pair("0.5", "0.500002", False)
        self.pair("0.5", "0.499998", False)
        self.pair("0.0", "0.000001", True)
        self.pair("0.0", "-0.000001", True)
        self.pair("0.0", "0.0000011", False)
        self.pair("0.000001", "0.000002", True)
        self.pair("0.000001", "0.000003", False)

    def test_relative_tolerance_is_measured_against_the_golden(self):
        self.pair("1000000.0", "1000001.0", True)
        self.pair("1000000.0", "999999.0", True)
        self.pair("1000000.0", "1000001.5", False)
        self.pair("1000000.0", "999998.5", False)
        self.pair("-2000000.0", "-2000002.0", True)
        self.pair("-2000000.0", "-2000002.5", False)
        self.pair("1e300", "1.0000001e300", True)
        self.pair("1e300", "1.00001e300", False)

    def test_sign_matters(self):
        self.pair("1.5", "-1.5", False)

    def test_an_integer_and_a_float_are_different_types(self):
        self.pair("2", "2.0", False)
        self.pair("2.0", "2", False)
        self.pair("2", "2.000001", False)
        self.pair("0", "0.0", False)
        self.pair("2.0", "2.0", True)
        self.pair("1e+300", "1e+300", True)
        self.pair("9007199254740992.0", "9007199254740993.0", True)
        self.pair("9007199254740992", "9007199254740993", False)

    def test_non_finite_values_as_strings(self):
        for name in ("NaN", "+Infinity", "-Infinity"):
            self.value(name, name)
            self.value(name, 0.0, same=False)
            self.value(0.0, name, same=False)
        self.value("+Infinity", "-Infinity", same=False)
        self.value("NaN", "+Infinity", same=False)

    def test_two_integers_get_no_tolerance_however_large(self):
        self.pair("1000000000", "1000000001", False)
        self.pair("1000000000.0", "1000000001.0", True)

    def test_non_finite_literals_are_not_json_and_never_parse(self):
        for literal in ("NaN", "Infinity", "-Infinity"):
            for template in ('{"schema": 1, "records": [{"key": "k", "value": %s}]}', '[%s]', '%s',
                             '{"schema": 1, "records": [{"key": "k", "kind": "geometry", "scale": %s, "value": 1.0}]}'):
                with self.assertRaises(ValueError, msg=template % literal):
                    raw(template % literal)

    def test_a_non_finite_number_built_in_memory_never_matches(self):
        from decimal import Decimal
        for kind in (None, "color", "sample", "geometry"):
            for odd in (Decimal("NaN"), Decimal("Infinity"), Decimal("-Infinity"), float("nan"), float("inf")):
                document = {"schema": 1, "records": [rec("k", [odd], kind)]}
                self.differ(document, document)
                self.differ(doc(rec("k", [0.5], kind)), document)
                self.differ(document, doc(rec("k", [0.5], kind)))

    def test_negative_zero_is_zero(self):
        self.pair("0.0", "-0.0", True)
        self.pair("-0.0", "0.000001", True)
        self.pair("-0.0", "0.0000011", False)

    def test_tolerances_do_not_apply_inside_strings(self):
        self.value("0.5", "0.500001", same=False)


class Geometry(Base):
    def test_one_pixel_at_each_scale(self):
        for scale, inside, outside in ((1, 1.0, 1.000001), (2, 0.5, 0.500001), (3, 0.333333, 0.333334)):
            for sign in (1, -1):
                self.value([10.0, 20.0, 100.0, 50.0], [10.0, 20 + sign * inside, 100.0, 50.0], "geometry", scale=scale)
                self.value([10.0, 20.0, 100.0, 50.0], [10.0, 20 + sign * outside, 100.0, 50.0], "geometry", same=False, scale=scale)

    def test_every_component_is_checked(self):
        golden = [10.0, 20.0, 100.0, 50.0]
        for index in range(4):
            actual = list(golden)
            actual[index] += 1.5
            self.value(golden, actual, "geometry", same=False, scale=1)

    def test_objects_are_geometry_too(self):
        self.value({"x": 0.0, "y": 0.0, "width": 100.0, "height": 50.0}, {"x": 0.0, "y": 1.0, "width": 101.0, "height": 50.0}, "geometry", scale=1)
        self.value({"x": 0.0, "y": 0.0, "width": 100.0, "height": 50.0}, {"x": 0.0, "y": 2.0, "width": 100.0, "height": 50.0}, "geometry", same=False, scale=1)

    def test_without_a_scale_the_pixel_is_the_smallest_one(self):
        self.value([0.0, 0.0], [0.0, 0.333333], "geometry")
        self.value([0.0, 0.0], [0.0, 0.333334], "geometry", same=False)
        self.value([0.0, 0.0], [-0.333334, 0.0], "geometry", same=False)

    def test_scale_must_be_a_device_scale_and_agree(self):
        for kind in ("geometry", "snapshot"):
            value = [0.0, 0.0] if kind == "geometry" else {"class": "UIView"}
            for scale in (0, -2, True, 4, 0.5, 2.5, 1e-9, 1e9, "2", None, [2]):
                self.differ(doc(rec("k", value, kind, scale=scale)), doc(rec("k", value, kind, scale=scale)), "scale")
            for scale in (1, 2, 3, 2.0):
                self.same(doc(rec("k", value, kind, scale=scale)), doc(rec("k", value, kind, scale=scale)))
            self.differ(doc(rec("k", value, kind, scale=3)), doc(rec("k", value, kind, scale=1)), "scale")
            self.differ(doc(rec("k", value, kind, scale=3)), doc(rec("k", value, kind)), "scale")
            self.differ(doc(rec("k", value, kind)), doc(rec("k", value, kind, scale=3)), "scale")
            self.differ(doc(rec("k", value, kind, scale=2)), doc(rec("k", value, kind, scale=7)), "scale")
            self.differ(doc(rec("k", value, kind, scale=7)), doc(rec("k", value, kind, scale=2)), "scale")

    def test_a_scale_below_one_cannot_widen_the_pixel(self):
        golden, actual = rec("k", [0.0], "geometry", scale=0.001), rec("k", [900.0], "geometry", scale=0.001)
        self.differ(doc(golden), doc(actual), "scale")

    def test_the_result_cannot_choose_a_looser_scale(self):
        self.differ(doc(rec("k", [0.0, 0.0], "geometry", scale=3)), doc(rec("k", [0.0, 0.9], "geometry", scale=1)))

    def test_a_plain_value_named_frame_gets_no_pixel_tolerance(self):
        self.value({"frame": [0, 0, 100, 50]}, {"frame": [0, 0, 101, 50]}, same=False)
        self.value({"frame": [0.0, 0.0]}, {"frame": [0.0, 0.5]}, same=False)


class Colors(Base):
    def test_color_components_within_one_255th(self):
        self.value([0.5, 0.5, 0.5, 1.0], [0.503921, 0.496079, 0.5, 1.0], "color")
        self.value([0.5, 0.5, 0.5, 1.0], [0.503922, 0.5, 0.5, 1.0], "color", same=False)
        self.value([0.5, 0.5, 0.5, 1.0], [0.5, 0.496078, 0.5, 1.0], "color", same=False)
        self.value([0.5, 0.5, 0.5, 1.0], [0.5, 0.5, 0.5, 0.99], "color", same=False)

    def test_sample_components_within_two_255ths(self):
        self.value([0.5, 0.5, 0.5, 1.0], [0.507843, 0.492157, 0.5, 1.0], "sample")
        self.value([0.5, 0.5, 0.5, 1.0], [0.507844, 0.5, 0.5, 1.0], "sample", same=False)
        self.value([0.5, 0.5, 0.5, 1.0], [0.5, 0.5, 0.492156, 1.0], "sample", same=False)

    def test_a_sample_is_looser_than_a_color_and_a_color_than_a_float(self):
        self.value([0.5], [0.506], "sample")
        self.value([0.5], [0.506], "color", same=False)
        self.value([0.5], [0.502], "color")
        self.value([0.5], [0.502], same=False)

    def test_several_samples_in_one_record(self):
        self.value({"inside": [1.0, 0.0, 0.0, 1.0], "outside": [0.0, 0.0, 0.0, 0.0]}, {"inside": [0.995, 0.0, 0.0, 1.0], "outside": [0.0, 0.007, 0.0, 0.0]}, "sample")
        self.value({"inside": [1.0, 0.0, 0.0, 1.0], "outside": [0.0, 0.0, 0.0, 0.0]}, {"inside": [1.0, 0.0, 0.0, 1.0], "outside": [0.0, 0.01, 0.0, 0.0]}, "sample", same=False)

    def test_null_color_is_exact(self):
        self.value(None, [0, 0, 0, 0], "color", same=False)
        self.value([0, 0, 0, 0], None, "color", same=False)
        self.value(None, None, "color")


class Kinds(Base):
    def test_the_kind_must_agree(self):
        for golden, actual in (("value", "sample"), ("color", "sample"), ("sample", "color"), (None, "color"), ("color", None)):
            self.differ(doc(rec("k", [0.5], golden)), doc(rec("k", [0.5], actual)), "record")

    def test_an_unknown_kind_never_passes(self):
        self.differ(doc(rec("k", 1, "loose")), doc(rec("k", 1, "loose")), "unknown kind")
        self.differ(doc(rec("k", 1)), doc(rec("k", 1, "loose")), "unknown kind")

    def test_record_keys_and_order(self):
        a, b = rec("a", 1), rec("b", 2)
        self.same(doc(a, b), doc(a, b))
        self.differ(doc(a, b), doc(b, a), "keys")
        self.differ(doc(a, b), doc(a), "keys")
        self.differ(doc(a), doc(a, b), "keys")
        self.differ(doc(a), doc(), "keys")

    def test_a_key_recorded_twice_or_empty_is_malformed(self):
        a, b, empty = rec("a", 1), rec("b", 2), rec("", 1)
        self.differ(doc(a, a), doc(a, a), "twice")
        self.differ(doc(a, b), doc(a, b, a), "twice")
        self.differ(doc(a, b, a), doc(a, b), "twice")
        self.differ(doc(empty), doc(empty), "malformed")

    def test_a_golden_without_records_compares_nothing_and_never_passes(self):
        self.differ(doc(), doc(), "no records")
        self.differ(doc(), doc(rec("a", 1)), "no records")

    def test_the_schema_is_required_and_other_top_level_fields_are_ignored(self):
        def document(**fields):
            return {k: v for k, v in dict(doc(rec("k", 1)), **fields).items() if v is not None}
        self.same(document(schema=1, screenshots=["a"], probe="x"), document(schema=1, screenshots=[], probe="y"))
        for bad in (2, 0, None, "1", True, 1.0, [1]):
            self.differ(document(schema=1), document(schema=bad), "schema")
            self.differ(document(schema=bad), document(schema=1), "schema")
            self.differ(document(schema=bad), document(schema=bad), "schema")

    def test_malformed_documents_never_pass(self):
        good = doc(rec("k", 1))
        shaped = lambda records: {"schema": 1, "records": records}
        for bad in ({}, {"schema": 1}, shaped({}), shaped([1]), shaped([{"key": "k"}]), shaped([{"value": 1}]),
                    shaped([{"key": 1, "value": 1}]), shaped([{"key": "k", "value": 1, "kind": ["value"]}]),
                    shaped([{"key": "k", "value": 1, "kind": None}]), [], None, "records"):
            self.differ(good, bad, "malformed")
            self.differ(bad, good, "malformed")
            self.differ(bad, bad, "malformed")

    def test_extra_record_fields_are_compared(self):
        self.differ(doc(rec("k", 1, note="a")), doc(rec("k", 1, note="b")))
        self.differ(doc(rec("k", 1, note="a")), doc(rec("k", 1)))

    def test_deep_nesting_does_not_pass_by_accident(self):
        deep_a, deep_b = 1, 2
        for _ in range(5000):
            deep_a, deep_b = [deep_a], [deep_b]
        self.differ({"schema": 1, "records": [{"key": "k", "value": deep_a}]}, {"schema": 1, "records": [{"key": "k", "value": deep_b}]})
        self.differ({"schema": 1, "records": [{"key": "k", "value": deep_a}]}, {"schema": 1, "records": [{"key": "k", "value": deep_a}]}, "deep")

    def test_the_number_of_reported_differences_is_bounded(self):
        differences = self.differ(doc(rec("k", list(range(1000)))), doc(rec("k", list(range(1, 1001)))))
        self.assertLessEqual(len(differences), compare.MAX_DIFFS)


def line(location, length, width, height=16.0):
    return {"range": [location, length], "width": width, "height": height}


def text(lines, width, height, **extra):
    value = {"lines": lines, "width": width, "height": height}
    value.update(extra)
    return value


class TextWithTestFonts(Base):
    golden = text([line(0, 5, 40.0), line(5, 4, 32.0)], 40.0, 32.0)

    def variant(self, change):
        value = copy.deepcopy(self.golden)
        change(value)
        return value

    def test_sizes_within_half_a_point(self):
        self.value(self.golden, self.variant(lambda v: v.update(width=40.5, height=31.5)), "text")
        self.value(self.golden, self.variant(lambda v: v.update(width=40.500001)), "text", same=False)
        self.value(self.golden, self.variant(lambda v: v.update(height=31.499999)), "text", same=False)

    def test_line_sizes_within_half_a_point(self):
        self.value(self.golden, self.variant(lambda v: v["lines"][1].update(width=32.5, height=15.5)), "text")
        self.value(self.golden, self.variant(lambda v: v["lines"][1].update(width=32.6)), "text", same=False)
        self.value(self.golden, self.variant(lambda v: v["lines"][0].update(height=16.6)), "text", same=False)

    def test_line_count_is_exact(self):
        self.value(self.golden, self.variant(lambda v: v["lines"].pop()), "text", same=False)
        self.value(self.golden, self.variant(lambda v: v["lines"].append(line(9, 1, 8.0))), "text", same=False)

    def test_line_ranges_are_exact(self):
        self.value(self.golden, self.variant(lambda v: v["lines"][0].update(range=[0, 6])), "text", same=False)
        self.value(self.golden, self.variant(lambda v: v["lines"][1].update(range=[6, 4])), "text", same=False)

    def test_other_numbers_keep_the_float_rule(self):
        golden = text([dict(line(0, 5, 40.0), origin=[0.0, 12.0])], 40.0, 16.0)
        moved = copy.deepcopy(golden)
        moved["lines"][0]["origin"][1] = 12.4
        self.value(golden, moved, "text", same=False)

    def test_a_text_record_needs_lines(self):
        self.differ(doc(rec("k", {"width": 1}, "text")), doc(rec("k", {"width": 1}, "text")), "malformed")
        self.differ(doc(rec("k", self.golden, "text")), doc(rec("k", {"width": 40.0, "height": 32.0}, "text")), "malformed")
        self.differ(doc(rec("k", self.golden, "text")), doc(rec("k", [1], "text")), "malformed")

    def test_half_a_point_does_not_reach_a_plain_value(self):
        self.value({"width": 40.0}, {"width": 40.4}, same=False)


class TextWithTheSystemFont(Base):
    golden = text([line(0, 5, 40.0), line(5, 4, 32.0)], 100.0, 32.0)

    def check(self, actual, same=True):
        check = self.same if same else self.differ
        check(doc(rec("k", self.golden, "text")), doc(rec("k", actual, "text")), system_font=True)

    def test_sizes_within_the_larger_of_five_percent_and_two_points(self):
        self.check(text(self.golden["lines"], 105.0, 34.0))
        self.check(text(self.golden["lines"], 95.0, 30.0))
        self.check(text(self.golden["lines"], 105.000001, 32.0), same=False)
        self.check(text(self.golden["lines"], 94.999999, 32.0), same=False)
        self.check(text(self.golden["lines"], 100.0, 34.000001), same=False)
        self.check(text(self.golden["lines"], 100.0, 29.999999), same=False)

    def test_five_percent_is_of_the_golden(self):
        golden = text([], 1000.0, 10.0)
        self.same(doc(rec("k", golden, "text")), doc(rec("k", text([], 1050.0, 10.0), "text")), system_font=True)
        self.differ(doc(rec("k", golden, "text")), doc(rec("k", text([], 1050.1, 10.0), "text")), system_font=True)
        self.differ(doc(rec("k", golden, "text")), doc(rec("k", text([], 1052.0, 10.0), "text")), system_font=True)
        self.same(doc(rec("k", text([], 1052.0, 10.0), "text")), doc(rec("k", golden, "text")), system_font=True)

    def test_line_count_is_exact_but_line_contents_are_not_compared(self):
        self.check(text([line(0, 6, 47.0), line(6, 3, 20.0)], 100.0, 32.0))
        self.check(text([line(0, 9, 70.0)], 100.0, 32.0), same=False)
        self.check(text([line(0, 5, 40.0), line(5, 2, 16.0), line(7, 2, 16.0)], 100.0, 32.0), same=False)

    def test_the_loose_rule_needs_the_system_font_flag(self):
        actual = text(self.golden["lines"], 104.0, 32.0)
        self.differ(doc(rec("k", self.golden, "text")), doc(rec("k", actual, "text")))
        self.same(doc(rec("k", self.golden, "text")), doc(rec("k", actual, "text")), system_font=True)

    def test_other_kinds_are_not_loosened_by_the_flag(self):
        for kind, golden, actual, extra in (("value", 100.0, 101.0, {}), ("geometry", [100.0], [101.5], {"scale": 1}),
                                            ("color", [0.5], [0.51], {}), ("sample", [0.5], [0.51], {})):
            self.differ(doc(rec("k", golden, kind, **extra)), doc(rec("k", actual, kind, **extra)), system_font=True)

    def test_other_text_fields_stay_exact(self):
        self.differ(doc(rec("k", text([], 10.0, 10.0, string="a"), "text")), doc(rec("k", text([], 10.0, 10.0, string="b"), "text")), system_font=True)


def node(cls, frame=(0, 0, 10, 10), children=None, **fields):
    value = {"class": cls, "frame": list(frame), "bounds": [0, 0, frame[2], frame[3]], "isHidden": False, "alpha": 1.0}
    value.update(fields)
    if children is not None:
        value["children"] = children
    return value


def private(children, **fields):
    return node(compare.PRIVATE, children=children, **fields)


def measured(value):
    """The tree with every integer written as ProbeKit writes a CGFloat, with a fractional part."""
    if type(value) is int:
        return float(value)
    if type(value) is list:
        return [measured(v) for v in value]
    if type(value) is dict:
        return {k: measured(v) for k, v in value.items()}
    return value


class Snapshots(Base):
    def snap(self, golden, actual, same=True, scale=2, expect=None):
        g, a = doc(rec("k", measured(golden), "snapshot", scale=scale)), doc(rec("k", measured(actual), "snapshot", scale=scale))
        if same:
            self.same(g, a)
        else:
            self.differ(g, a, expect)

    def tree(self, **label):
        fields = dict({"text": "Hi", "fontSize": 17.0}, **label)
        return node("UIView", (0, 0, 320, 480), [node("UILabel", (10, 20, 100, 21), **fields), node("UIButton", (10, 60, 80, 44))])

    def test_identical_trees_pass(self):
        self.snap(self.tree(), self.tree())

    def test_class_names_are_exact(self):
        actual = self.tree()
        actual["children"][0]["class"] = "UITextView"
        self.snap(self.tree(), actual, same=False, expect="UILabel")

    def test_frame_and_bounds_within_one_pixel(self):
        actual = self.tree()
        actual["children"][0]["frame"] = [10.5, 19.5, 100.5, 21]
        actual["children"][0]["bounds"] = [0, 0, 100.5, 21]
        self.snap(self.tree(), actual)
        actual["children"][0]["frame"][3] = 21.500001
        self.snap(self.tree(), actual, same=False, expect="frame")
        actual = self.tree()
        actual["children"][1]["bounds"][2] = 80.6
        self.snap(self.tree(), actual, same=False, expect="bounds")

    def test_the_pixel_depends_on_the_scale(self):
        actual = self.tree()
        actual["children"][0]["frame"][0] = 10.9
        self.snap(self.tree(), actual, scale=1)
        self.snap(self.tree(), actual, scale=2, same=False)

    def test_layer_position_and_bounds_within_one_pixel_and_the_rest_by_the_float_rule(self):
        layer = {"position": [60, 30.5], "bounds": [0, 0, 100, 21], "transform": [1, 0, 0, 1, 0, 0], "cornerRadius": 4.0, "opacity": 1.0}
        for key, value, same in (("position", [60.5, 30.5], True), ("position", [60.6, 30.5], False), ("bounds", [0, 0, 100.5, 21], True),
                                 ("bounds", [0, 0, 100, 21.6], False), ("cornerRadius", 4.000001, True), ("cornerRadius", 4.4, False),
                                 ("opacity", 0.99, False), ("transform", [1, 0, 0, 1, 0.4, 0], False)):
            self.snap(self.tree(layer=layer), self.tree(layer=dict(layer, **{key: value})), same=same)

    def test_nested_layer_transform_and_opacity_use_the_general_tolerance(self):
        identity = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]

        def tree(transform, opacity):
            layer = {"position": [6, 4], "bounds": [0, 0, 12, 8], "transform": transform,
                     "cornerRadius": 2.0, "opacity": opacity}
            inner = node("UIView", (3, 4, 12, 8), layer=layer, rootFrame=[13, 24, 12, 8])
            return node("UIView", children=[private([inner])])

        golden = tree(identity, 0.5)
        for sign in (-1, 1):
            for difference, same in ((0.000001, True), (0.000002, False)):
                transform = list(identity)
                transform[12] = sign * difference
                self.snap(golden, tree(transform, 0.5), same=same, expect="transform")
                self.snap(golden, tree(identity, 0.5 + sign * difference), same=same, expect="opacity")

    def test_colors_within_one_255th(self):
        for key in ("backgroundColor", "tintColor"):
            golden = self.tree(**{key: [0.2, 0.4, 0.6, 1.0]})
            self.snap(golden, self.tree(**{key: [0.2039, 0.4, 0.6, 1.0]}))
            self.snap(golden, self.tree(**{key: [0.2, 0.4, 0.6045, 1.0]}), same=False, expect=key)
            self.snap(golden, self.tree(**{key: None}), same=False, expect=key)

    def test_other_properties(self):
        for key, golden, actual, same in (("isHidden", False, True, False), ("alpha", 1.0, 0.99, False), ("alpha", 0.5, 0.500001, True),
                                          ("text", "Hi", "Hi!", False), ("fontSize", 17.0, 17.4, False)):
            self.snap(self.tree(**{key: golden}), self.tree(**{key: actual}), same=same)

    def test_missing_and_extra_properties(self):
        actual = self.tree()
        del actual["children"][0]["text"]
        self.snap(self.tree(), actual, same=False, expect="text")
        self.snap(actual, self.tree(), same=False, expect="text")

    def test_children_count_and_order(self):
        actual = self.tree()
        actual["children"].reverse()
        self.snap(self.tree(), actual, same=False)
        actual = self.tree()
        actual["children"].pop()
        self.snap(self.tree(), actual, same=False, expect="expected nodes")
        self.snap(actual, self.tree(), same=False, expect="expected nodes")
        actual = self.tree()
        actual["children"][1]["children"] = [node("UIImageView")]
        self.snap(self.tree(), actual, same=False, expect="expected nodes")

    def test_missing_children_means_no_children(self):
        self.snap(node("UIView"), node("UIView", children=[]))

    def test_accessibility_elements(self):
        element = {"label": "Hi", "value": None, "traits": ["staticText"], "frame": [10, 20, 100, 21]}
        golden = self.tree(accessibility=[element])
        self.snap(golden, self.tree(accessibility=[dict(element, frame=[10.5, 20, 100, 21])]))
        self.snap(golden, self.tree(accessibility=[dict(element, frame=[10.6, 20, 100, 21])]), same=False)
        self.snap(golden, self.tree(accessibility=[dict(element, label="Ho")]), same=False)
        self.snap(golden, self.tree(accessibility=[dict(element, traits=["button"])]), same=False)
        self.snap(golden, self.tree(accessibility=[]), same=False)

    def test_a_list_of_roots(self):
        self.snap([node("UIView"), node("UILabel")], [node("UIView"), node("UILabel")])
        self.snap([node("UIView"), node("UILabel")], [node("UIView")], same=False)

    def test_malformed_nodes_never_pass(self):
        for bad in ({"frame": [0, 0, 1, 1]}, {"class": 3}, "UIView", {"class": "UIView", "children": {}}, [None]):
            self.snap(bad, bad, same=False, expect="malformed")
            self.snap(node("UIView"), bad, same=False, expect="malformed")
        self.snap(node("UIView", children=[1]), node("UIView", children=[1]), same=False, expect="malformed")


PROBEKIT_DOCUMENT = """
{
  "probe": "UIKit/UILabel/basic",
  "records": [
    {
      "key": "count",
      "kind": "value",
      "value": 2
    },
    {
      "key": "tree",
      "kind": "snapshot",
      "value": {
        "accessibilityElements": [
          {"frame": [10.0, 20.0, 100.0, 21.0], "label": "Hi", "traits": 64, "value": null}
        ],
        "alpha": 1.0,
        "backgroundColor": [1.0, 1.0, 1.0, 1.0],
        "bounds": [0.0, 0.0, 320.0, 480.0],
        "children": [
          {
            "alpha": 1.0,
            "backgroundColor": null,
            "bounds": [0.0, 0.0, 320.0, 480.0],
            "children": [
              {
                "accessibility": {"frame": [10.0, 20.0, 100.0, 21.0], "label": "Hi", "traits": 64, "value": null},
                "alpha": 1.0,
                "backgroundColor": null,
                "bounds": [0.0, 0.0, 100.0, 20.333333],
                "children": [],
                "class": "UILabel",
                "frame": [10.0, 20.0, 100.0, 20.333333],
                "isHidden": false,
                "layer": {
                  "bounds": [0.0, 0.0, 100.0, 20.333333],
                  "cornerRadius": 0.0,
                  "opacity": 1.0,
                  "position": [60.0, 30.166667],
                  "transform": [1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0]
                },
                "rootFrame": [10.0, 20.0, 100.0, 20.333333],
                "text": {"pointSize": 17.0, "string": "Hi"},
                "tintColor": [0.0, 0.478431, 1.0, 1.0]
              }
            ],
            "class": "<private>",
            "frame": [0.0, 0.0, 320.0, 480.0],
            "isHidden": false,
            "layer": {"bounds": [0.0, 0.0, 320.0, 480.0], "cornerRadius": 0.0, "opacity": 1.0, "position": [160.0, 240.0], "transform": []},
            "rootFrame": [0.0, 0.0, 320.0, 480.0],
            "tintColor": null
          }
        ],
        "class": "UIView",
        "frame": [0.0, 0.0, 320.0, 480.0],
        "isHidden": false,
        "layer": {"bounds": [0.0, 0.0, 320.0, 480.0], "cornerRadius": 0.0, "opacity": 1.0, "position": [160.0, 240.0], "transform": []},
        "rootFrame": [0.0, 0.0, 320.0, 480.0],
        "tintColor": [0.0, 0.478431, 1.0, 1.0]
      }
    }
  ],
  "schema": 1,
  "screenshots": []
}
"""


class ProbeKitDocuments(Base):
    """A document laid out as conformance/ProbeKit/README.md describes."""

    def changed(self, old, new):
        self.assertEqual(PROBEKIT_DOCUMENT.count(old), 1, old)
        return raw(PROBEKIT_DOCUMENT.replace(old, new))

    def test_the_document_agrees_with_itself(self):
        self.same(raw(PROBEKIT_DOCUMENT), raw(PROBEKIT_DOCUMENT))

    def test_differences_within_the_rules_pass(self):
        for old, new in (('"rootFrame": [10.0, 20.0, 100.0, 20.333333]', '"rootFrame": [10.333333, 19.666667, 100.0, 20.666666]'),
                         ('"frame": [10.0, 20.0, 100.0, 20.333333]', '"frame": [77.0, 20.0, 100.0, 20.333333]'),
                         ('"position": [60.0, 30.166667]', '"position": [99.0, 30.166667]'),
                         ('"class": "<private>",\n            "frame": [0.0, 0.0, 320.0, 480.0]', '"class": "<private>",\n            "frame": [5.0, 5.0, 5.0, 5.0]'),
                         ('"backgroundColor": [1.0, 1.0, 1.0, 1.0]', '"backgroundColor": [0.996079, 1.0, 1.0, 1.0]'),
                         ('"bounds": [0.0, 0.0, 100.0, 20.333333],\n                "children"', '"bounds": [0.0, 0.0, 100.0, 20.0],\n                "children"'),
                         ('"cornerRadius": 0.0,\n                  "opacity": 1.0', '"cornerRadius": 0.000001,\n                  "opacity": 1.0'),
                         ('"screenshots": []', '"screenshots": ["shot"]')):
            self.same(raw(PROBEKIT_DOCUMENT), self.changed(old, new))

    def test_differences_outside_the_rules_fail(self):
        for old, new in (('"rootFrame": [10.0, 20.0, 100.0, 20.333333]', '"rootFrame": [10.333335, 20.0, 100.0, 20.333333]'),
                         ('"backgroundColor": [1.0, 1.0, 1.0, 1.0]', '"backgroundColor": [0.996077, 1.0, 1.0, 1.0]'),
                         ('"bounds": [0.0, 0.0, 100.0, 20.333333],\n                "children"', '"bounds": [0.0, 0.0, 100.0, 19.999998],\n                "children"'),
                         ('"cornerRadius": 0.0,\n                  "opacity": 1.0', '"cornerRadius": 0.000002,\n                  "opacity": 1.0'),
                         ('"text": {"pointSize": 17.0, "string": "Hi"}', '"text": {"pointSize": 17.0, "string": "Ho"}'),
                         ('"text": {"pointSize": 17.0, "string": "Hi"}', '"text": {"pointSize": 17.5, "string": "Hi"}'),
                         ('"accessibility": {"frame": [10.0, 20.0, 100.0, 21.0], "label": "Hi", "traits": 64', '"accessibility": {"frame": [10.0, 20.0, 100.0, 21.0], "label": "Hi", "traits": 65'),
                         ('"accessibility": {"frame": [10.0, 20.0, 100.0, 21.0]', '"accessibility": {"frame": [10.0, 20.5, 100.0, 21.0]'),
                         ('{"frame": [10.0, 20.0, 100.0, 21.0], "label": "Hi", "traits": 64, "value": null}\n        ]', '{"frame": [10.0, 20.0, 100.0, 21.0], "label": "Hi", "traits": 64, "value": "x"}\n        ]'),
                         ('"class": "UILabel"', '"class": "UITextView"'),
                         ('"class": "UILabel"', '"class": "<private>"'),
                         ('"isHidden": false,\n                "layer"', '"isHidden": true,\n                "layer"'),
                         ('"value": 2', '"value": 3'),
                         ('"value": 2', '"value": 2.0'),
                         ('"kind": "snapshot"', '"kind": "value"'),
                         ('"schema": 1', '"schema": 2')):
            self.differ(raw(PROBEKIT_DOCUMENT), self.changed(old, new))
            self.differ(self.changed(old, new), raw(PROBEKIT_DOCUMENT))


class PrivateNodes(Base):
    snap = Snapshots.snap

    def label(self, window, frame=(0, 0, 100, 21), **fields):
        return dict(node("UILabel", (0, 0, 100, 21), rootFrame=list(window), **fields), frame=list(frame))

    def test_the_private_node_itself_is_not_compared(self):
        golden = node("UIView", children=[private([self.label((10, 20, 100, 21))], frame=[10, 20, 100, 21], alpha=0.5)])
        actual = node("UIView", children=[private([self.label((10, 20, 100, 21))], frame=[0, 0, 5, 5], alpha=1.0, extra="x")])
        self.snap(golden, actual)

    def test_the_existence_and_nesting_of_private_nodes_are_not_compared(self):
        label = self.label((10, 20, 100, 21))
        golden = node("UIView", children=[private([private([label])])])
        self.snap(golden, node("UIView", children=[private([label])]))
        self.snap(golden, node("UIView", children=[dict(label, frame=[10, 20, 100, 21])]))
        self.snap(node("UIView", children=[dict(label, frame=[10, 20, 100, 21])]), golden)
        self.snap(node("UIView", children=[private([]), label, private([])]), node("UIView", children=[label]))

    def test_public_nodes_beneath_are_compared_by_window_frame(self):
        golden = node("UIView", children=[private([self.label((10, 20, 100, 21))])])
        self.snap(golden, node("UIView", children=[private([self.label((10.5, 20, 100, 21), frame=(3, 4, 5, 6))])]))
        self.snap(golden, node("UIView", children=[private([self.label((10.6, 20, 100, 21))])]), same=False, expect="rootFrame")
        self.snap(golden, node("UIView", children=[private([self.label((10, 20, 100, 22))])]), same=False, expect="rootFrame")

    def test_a_public_node_beneath_keeps_its_other_rules(self):
        golden = node("UIView", children=[private([self.label((10, 20, 100, 21), text="a")])])
        self.snap(golden, node("UIView", children=[private([self.label((10, 20, 100, 21), text="b")])]), same=False, expect="text")
        self.snap(golden, node("UIView", children=[private([node("UIButton", rootFrame=[10, 20, 100, 21], text="a")])]), same=False)
        self.snap(golden, node("UIView", children=[private([dict(self.label((10, 20, 100, 21), text="a"), bounds=[0, 0, 100, 25])])]), same=False, expect="bounds")
        self.snap(golden, node("UIView", children=[private([])]), same=False, expect="expected nodes")
        self.snap(golden, node("UIView", children=[private([self.label((10, 20, 100, 21), text="a"), self.label((0, 0, 1, 1))])]), same=False)

    def test_layer_position_beneath_a_private_node_is_not_compared(self):
        golden = node("UIView", children=[private([self.label((10, 20, 100, 21), layer={"position": [50, 10], "opacity": 1.0})])])
        self.snap(golden, node("UIView", children=[private([self.label((10, 20, 100, 21), layer={"position": [9, 9], "opacity": 1.0})])]))
        self.snap(golden, node("UIView", children=[private([self.label((10, 20, 100, 21), layer={"position": [50, 10], "opacity": 0.5})])]), same=False)

    def test_children_of_a_public_node_beneath_are_ordinary_again(self):
        def tree(child_frame):
            inner = node("UIImageView", child_frame)
            return node("UIView", children=[private([dict(self.label((10, 20, 100, 21)), children=[inner])])])
        self.snap(tree((1, 1, 5, 5)), tree((1.5, 1, 5, 5)))
        self.snap(tree((1, 1, 5, 5)), tree((2, 1, 5, 5)), same=False, expect="frame")

    def test_window_frame_is_ignored_where_the_frame_is_comparable(self):
        golden = node("UIView", children=[node("UILabel", (1, 1, 5, 5), rootFrame=[1, 1, 5, 5])])
        self.snap(golden, node("UIView", children=[node("UILabel", (1, 1, 5, 5), rootFrame=[9, 9, 5, 5])]))
        self.snap(golden, node("UIView", children=[node("UILabel", (3, 1, 5, 5), rootFrame=[1, 1, 5, 5])]), same=False)

    def test_window_frame_is_required_beneath_a_private_node(self):
        without = node("UIView", children=[private([node("UILabel")])])
        self.snap(without, without, same=False, expect="rootFrame")
        with_frame = node("UIView", children=[private([self.label((0, 0, 10, 10))])])
        self.snap(with_frame, without, same=False, expect="rootFrame")

    def test_a_private_root(self):
        self.snap(private([self.label((0, 0, 10, 10))]), private([private([self.label((0, 0, 10, 10))])]))
        self.snap(private([self.label((0, 0, 10, 10))]), private([]), same=False)

    def test_hiding_everything_as_private_does_not_pass(self):
        golden = node("UIView", children=[node("UILabel")])
        self.snap(golden, private([]), same=False)
        self.snap(golden, node("UIView", children=[private([])]), same=False)
        self.snap(golden, private([node("UIView", rootFrame=[0, 0, 10, 10], children=[private([])])]), same=False)


class AppTrees(unittest.TestCase):
    """The comparison `tools/app-scenario` makes of an app's tree, driven through its replay."""

    def node(self, name, children=(), **fields):
        return dict({"class": name, "frame": [0, 0, 100, 40], "bounds": [0, 0, 100, 40], "rootFrame": [0, 0, 100, 40],
                     "isHidden": False, "alpha": 1.0, "children": list(children)}, **fields)

    def replay(self, golden, actual):
        runner = runpy.run_path(os.path.join(os.path.dirname(__file__), "..", "app-scenario"))
        step = {"id": "launch", "action": "launch", "wait": {}}
        output = io.StringIO()
        with mock.patch.dict(runner["replay_steps"].__globals__, {"capture": mock.Mock(return_value=(raw(json.dumps(actual)), True))}), \
                contextlib.redirect_stdout(output):
            status = runner["replay_steps"](mock.Mock(), [step],
                                            [{"tree": raw(json.dumps(golden)), "waitHeldAtFirstReading": True}])
        lines = output.getvalue().splitlines()
        self.assertEqual(status, 0 if lines == ["launch: PASS"] else 1)
        return [] if status == 0 else [line.replace("launch: FAIL: ", "", 1) for line in lines]

    def under(self, *views):
        """A window holding a button beneath the given <private> views, outermost first."""
        inner = self.node("UIButton")
        for fields in reversed(views):
            inner = self.node("<private>", [inner], **fields)
        return self.node("UIWindow", [inner])

    def shown(self, expected, got):
        return ["tree[0].children[0]: UIButton shows through its <private> views: expected alpha %s, got %s" % (expected, got)]

    def test_a_control_visible_on_one_side_only_differs(self):
        for unseen in ({"alpha": 0.0}, {"isHidden": True}, {"alpha": 0}):
            with self.subTest(unseen=unseen):
                differences = self.replay(self.under(unseen), self.under({}))
                self.assertEqual(len(differences), 1, differences)
                self.assertRegex(differences[0], r"^tree\[0\]\.children\[0\]: UIButton .*: expected alpha 0(\.0+)?, got 1(\.0+)?$")
                differences = self.replay(self.under({}), self.under(unseen))
                self.assertRegex(differences[0], r": expected alpha 1(\.0+)?, got 0(\.0+)?$")
                self.assertEqual(self.replay(self.under(unseen), self.under({"isHidden": True})), [])

    def test_the_products_of_the_dropped_views_are_compared_and_nothing_of_their_nesting(self):
        half = {"alpha": 0.5}
        self.assertEqual(self.replay(self.under(half, half), self.under({"alpha": 0.25})), [])
        self.assertEqual(self.replay(self.under(), self.under({}, {})), [])
        self.assertEqual(self.replay(self.under({"alpha": 0.5}), self.under({"alpha": 0.5000001})), [])
        self.assertEqual(self.replay(self.under(half), self.under({"alpha": 0.500002})), self.shown("0.5", "0.500002"))
        self.assertEqual(self.replay(self.under(half, half), self.under(half)), self.shown("0.25", "0.5"))

    def test_the_product_starts_again_at_a_public_node_and_applies_at_the_root(self):
        def tree(alpha):
            public = self.node("UIView", [self.node("<private>", [self.node("UIButton")])])
            return self.node("<private>", [self.node("UIWindow", [public])], alpha=alpha)
        self.assertEqual(self.replay(tree(0.5), tree(1.0)),
                         ["tree[0]: UIWindow shows through its <private> views: expected alpha 0.5, got 1.0"])

    def test_a_non_finite_alpha_matches_only_the_same_product(self):
        for special in ("NaN", "+Infinity", "-Infinity"):
            for other in ("NaN", "+Infinity", "-Infinity", 1.0):
                with self.subTest(special=special, other=other):
                    differences = self.replay(self.under({"alpha": special}), self.under({"alpha": other}))
                    self.assertEqual(differences, [] if special == other else self.shown(special, "1.0" if other == 1.0 else other))
        self.assertEqual(self.replay(self.under({"alpha": "+Infinity"}, {"alpha": 0.0}), self.under({"alpha": "NaN"})), [])

    def test_a_dropped_view_without_visibility_is_malformed(self):
        for fields in ({"alpha": None}, {"alpha": "1"}, {"alpha": [1]}, {"alpha": True}, {"isHidden": 0}):
            with self.subTest(fields=fields), self.assertRaises(Exception) as raised:
                self.replay(self.under({}), self.under(fields))
            # tools/app-scenario imports the comparator under its package name, with its own classes.
            self.assertEqual((type(raised.exception).__name__, str(raised.exception)),
                             ("Malformed", 'result: a <private> node of an app\'s tree needs "isHidden" and "alpha"'))

    def test_a_product_beyond_the_comparable_range_stops_the_replay(self):
        text = json.dumps(self.under(*[{"alpha": "HUGE"}] * 3)).replace('"HUGE"', "1e400")
        runner = runpy.run_path(os.path.join(os.path.dirname(__file__), "..", "app-scenario"))
        step = {"id": "launch", "action": "launch", "wait": {}}
        with mock.patch.dict(runner["replay_steps"].__globals__, {"capture": mock.Mock(return_value=(raw(text), True))}), \
                self.assertRaises(compare.decimal.Overflow) as raised:
            runner["replay_steps"](mock.Mock(), [step], [{"tree": raw(text), "waitHeldAtFirstReading": True}])
        output = io.StringIO()
        with mock.patch.dict(runner["main"].__globals__, {"replay": mock.Mock(side_effect=raised.exception)}), \
                mock.patch.object(sys, "argv", ["app-scenario", "--fixture", "name"]), contextlib.redirect_stderr(output):
            self.assertEqual(runner["main"](), 1)
        self.assertTrue(output.getvalue().startswith("app-scenario: "), output.getvalue())

    def test_a_label_is_allowed_its_layer_width(self):
        def tree(width):
            label = self.node("UILabel", text={"string": "Title", "pointSize": 17.0},
                              layer={"bounds": [0, 0, width, 40], "position": [50, 20], "opacity": 1.0})
            return self.node("UIWindow", [label])
        self.assertEqual(self.replay(tree(100), tree(105)), [])
        self.assertEqual(self.replay(tree(100), tree(106)),
                         ["tree[0].children[0] UILabel.layer.bounds[2]: expected 100, got 106"])

    def typed(self, x=115.0, *, start=58.0, value="Abc", label="Find", traits=1024, kind="<private>", caret={}, field={}):
        """A window holding a text field: an icon, and a view from `start` holding the insertion point."""
        def view(name, left, width, children=(), **fields):
            frame = fields.pop("rootFrame", [left, 492.0, width, 22.0])
            return self.node(name, children, rootFrame=frame, **fields)
        inner = view("UIView", x, 2.0, **caret)
        area = view("<private>", start, 230.0, [view("<private>", x, 2.0, [inner])])
        entry = {"label": label, "value": value, "traits": traits, "frame": [17, 484, 308, 38]}
        outer = view(kind, 17.0, 308.0, [view("UIImageView", 30.0, 20.0), area], **dict({"accessibility": entry}, **field))
        return self.node("UIWindow", [outer])

    def test_what_is_behind_a_fields_text_may_move_as_far_as_the_text_may_widen(self):
        # 57 points behind the start of the text: 2.85 points. 10 points behind it: the 2 point floor.
        for x, inside, outside in ((115.0, 2.85, 2.86), (68.0, 2.0, 2.01), (258.0, 10.0, 10.01)):
            for sign in (1, -1):
                with self.subTest(x=x, sign=sign):
                    self.assertEqual(self.replay(self.typed(x), self.typed(x + sign * inside)), [])
                    differences = self.replay(self.typed(x), self.typed(x + sign * outside))
                    self.assertEqual(len(differences), 1, differences)
                    self.assertIn(".rootFrame[0]: expected", differences[0])

    def test_a_public_text_field_and_an_integer_spelling_are_judged_alike(self):
        def tree(x):
            return self.typed(x, kind="UITextField", traits=0)
        self.assertEqual(self.replay(tree(115), tree(117.5)), [])
        self.assertEqual(len(self.replay(tree(115), tree(118))), 1)

    def test_nothing_but_the_x_of_the_root_frame_is_loosened_behind_text(self):
        golden = self.typed()
        for rootFrame in ([115.0, 493.0, 2.0, 22.0], [115.0, 492.0, 3.0, 22.0], [115.0, 492.0, 2.0, 23.0]):
            with self.subTest(rootFrame=rootFrame):
                differences = self.replay(golden, self.typed(caret={"rootFrame": rootFrame}))
                self.assertEqual(len(differences), 1, differences)
                self.assertIn(".rootFrame[", differences[0])
        for x in ("NaN", "+Infinity", None):
            with self.subTest(x=x):
                self.assertEqual(len(self.replay(golden, self.typed(caret={"rootFrame": [x, 492.0, 2.0, 22.0]}))), 1)

    def test_a_different_text_and_a_field_without_text_stay_strict(self):
        strict = [({}, {"value": "Abd"}), ({"value": None}, {"value": None}), ({"value": ""}, {"value": ""}),
                  ({"value": "Find"}, {"value": "Find"}), ({"traits": 64}, {"traits": 64}),
                  ({}, {"field": {"accessibility": None}})]
        for recorded, shown in strict:
            with self.subTest(recorded=recorded, shown=shown):
                differences = self.replay(self.typed(**recorded), self.typed(116.0 + 0.5, **shown))
                self.assertTrue(any(".rootFrame[0]: expected 115.0, got 116.5" in d for d in differences), differences)

    def test_the_text_itself_and_the_field_stay_strict(self):
        differences = self.replay(self.typed(kind="UITextField"), self.typed(kind="UITextField", value="Abd"))
        self.assertTrue(any("accessibility.value" in d for d in differences), differences)
        under = self.node("<private>", [self.typed(kind="UITextField")["children"][0]])
        moved = copy.deepcopy(under)
        moved["children"][0]["rootFrame"][0] = 18.0
        self.assertEqual(self.replay(self.node("UIWindow", [under]), self.node("UIWindow", [moved])),
                         ["tree[0].children[0].rootFrame[0]: expected 17.0, got 18.0"])

    def test_the_same_difference_outside_a_text_field_and_in_a_probe_fails(self):
        def tree(x):
            caret = self.node("UIView", rootFrame=[x, 492.0, 2.0, 22.0])
            return self.node("UIWindow", [self.node("<private>", [caret], rootFrame=[58.0, 492.0, 230.0, 22.0])])
        self.assertEqual(self.replay(tree(115.0), tree(117.0)),
                         ["tree[0].children[0].rootFrame[0]: expected 115.0, got 117.0"])
        differences = []
        compare.compare_snapshot(raw(json.dumps(self.typed())), raw(json.dumps(self.typed(116.0))), "value",
                                 differences, compare.absolute(compare.Decimal("0.5")))
        self.assertTrue(any("rootFrame[0]: expected 115.0, got 116.0" in d for d in differences), differences)

    def test_every_difference_of_an_app_tree_is_listed(self):
        def tree(alpha):
            return self.node("UIWindow", [self.node("UIView", alpha=alpha) for _ in range(50)])
        self.assertEqual(self.replay(tree(1.0), tree(0.5)),
                         ["tree[0].children[%d].alpha: expected 1.0, got 0.5" % i for i in range(50)])
        many = [self.node("UIWindow", [self.node("UIView", **{"extra%02d" % i: i for i in range(30)})]) for _ in range(2)]
        many[1]["children"][0] = self.node("UIView", **{"extra%02d" % i: i + 1 for i in range(30)})
        self.assertEqual(len(self.replay(*many)), 30)


class IntegersUnderATolerance(Base):
    """§7.3: integers match exactly, whichever rule governs the numbers around them."""

    def test_no_rule_gives_an_integer_a_tolerance_or_a_float_for_a_partner(self):
        for kind in ("geometry", "color", "sample"):
            self.value([3], [3], kind)
            self.value([3], [4], kind, same=False)
            self.value([3], [3.0], kind, same=False)
            self.value([3.0], [3], kind, same=False)
            self.value([3.0], [3.001], kind)

    def test_in_a_snapshot(self):
        for key in ("frame", "bounds", "backgroundColor"):
            golden = doc(rec("k", {"class": "UIView", key: [1, 2.0]}, "snapshot", scale=1))
            self.same(golden, doc(rec("k", {"class": "UIView", key: [1, 2.001]}, "snapshot", scale=1)))
            self.differ(golden, doc(rec("k", {"class": "UIView", key: [2, 2.0]}, "snapshot", scale=1)), key)
            self.differ(golden, doc(rec("k", {"class": "UIView", key: [1.0, 2.0]}, "snapshot", scale=1)), key)

    def test_in_a_text_measurement(self):
        value = lambda width, count: {"lines": [], "width": width, "height": 10.0, "size": {"glyphs": count}}
        for system_font in (False, True):
            self.same(doc(rec("k", value(50.0, 7), "text")), doc(rec("k", value(50.4, 7), "text")), system_font=system_font)
            self.differ(doc(rec("k", value(50.0, 7), "text")), doc(rec("k", value(50.0, 8), "text")), "glyphs", system_font=system_font)
            self.differ(doc(rec("k", value(50, 7), "text")), doc(rec("k", value(50.0, 7), "text")), "width", system_font=system_font)


class Limits(unittest.TestCase):
    def test_tolerances_are_those_of_the_table_and_no_larger(self):
        from decimal import Decimal
        self.assertLessEqual(compare.COLOR[1] * 255, Decimal(1))
        self.assertGreater(compare.COLOR[1], Decimal("0.003921"))
        self.assertLessEqual(compare.SAMPLE[1] * 255, Decimal(2))
        self.assertGreater(compare.SAMPLE[1], Decimal("0.007843"))
        self.assertEqual(compare.TEXT_SIZE[1], Decimal("0.5"))
        self.assertEqual(compare.absolute(Decimal(1))[1], Decimal(1))
        self.assertEqual(compare.FLOAT_TOLERANCE, Decimal("0.000001"))

    def test_bounds_of_a_number(self):
        self.assertEqual((compare.MAX_NUMBER_LENGTH, compare.MAX_EXPONENT), (64, 400))
        self.assertLess(compare.MAX_NUMBER_LENGTH + compare.MAX_EXPONENT, compare.CONTEXT.Emax)
        self.assertTrue(compare.CONTEXT.traps[compare.decimal.Overflow])


class NumbersOutOfRange(Base):
    """R45: a number beyond the bounds is refused by its spelling, before any arithmetic,
    so every input here is a short string and nothing large is ever computed."""

    def pair(self, golden, actual, kind="value"):
        return [raw('{"schema": 1, "records": [{"key": "k", "kind": "%s", "value": [%s]}]}' % (kind, v)) for v in (golden, actual)]

    def test_a_number_beyond_the_bounds_is_unreadable_and_never_converted(self):
        too_long = "1" * (compare.MAX_NUMBER_LENGTH + 1)
        literals = ["1e401", "1E401", "1e+401", "1.5e-401", "-9e999999", "9e-999999", "1e99999999999999999999", "1.5e-99999999999999999999",
                    "0e99999999999999999999", too_long, "-" + too_long, "0." + too_long, too_long + "e1", "1e" + "0" * 70 + "1"]
        converted = []

        class Spy(compare.Decimal):
            def __new__(cls, value):
                converted.append(value)
                return super().__new__(cls, value)

        original = compare.Decimal
        compare.Decimal = Spy
        try:
            for literal in literals:
                for text in ("[%s]" % literal, '{"schema": 1, "records": [{"key": "k", "value": %s}]}' % literal):
                    with self.assertRaises(ValueError, msg=literal):
                        compare.loads(text)
            self.assertEqual(converted, [])
            compare.loads("[1.5]")
            self.assertEqual(converted, ["1.5"])
        finally:
            compare.Decimal = original

    def test_the_bounds_themselves_are_readable(self):
        longest = "1" * compare.MAX_NUMBER_LENGTH
        self.assertEqual(compare.loads("[%s]" % longest), [int(longest)])
        self.assertEqual(compare.loads("[-%s]" % longest[1:]), [-int(longest[1:])])
        for literal in ("1e400", "1E+400", "-1.5e-400", "1.7976931348623157e+308", "18446744073709551615", "-9223372036854775808"):
            value = compare.loads("[%s]" % literal)[0]
            self.assertEqual(str(value).lower().replace("+", ""), literal.lower().replace("+", ""))

    def test_the_largest_numbers_compare_by_the_rules(self):
        self.same(*self.pair("1e400", "1e400"))
        self.same(*self.pair("1e-400", "1e-400"))
        self.same(*self.pair("1.0000000e400", "1.0000005e400"))
        self.differ(*self.pair("1.000000e400", "1.000002e400"))
        self.differ(*self.pair("1e-400", "1.0"))
        for kind in ("value", "color", "sample", "geometry"):
            for golden, actual in (("1e400", "3e400"), ("1.0", "1e400"), ("1e400", "1.0"), ("-9e400", "9e400")):
                differences = self.differ(*self.pair(golden, actual, kind))
                self.assertLess(max(len(d) for d in differences), 200)
        frames = [raw('{"schema": 1, "records": [{"key": "k", "kind": "snapshot", "value": {"class": "V", "frame": [%s]}}]}' % v) for v in ("1e400", "3e400")]
        self.differ(*frames, expect="frame")
        self.same(frames[0], frames[0])

    def test_system_font_sizes_at_the_bounds(self):
        document = '{"schema": 1, "records": [{"key": "k", "kind": "text", "value": {"lines": [], "width": %s, "height": 1.0}}]}'
        golden, actual = raw(document % "9e400"), raw(document % "-9e400")
        self.differ(golden, actual, "width", system_font=True)
        self.differ(golden, actual, "width")
        self.same(golden, raw(document % "9.4e400"), system_font=True)
        self.differ(golden, raw(document % "9.5e400"), system_font=True)

    def test_a_scale_that_is_not_a_device_scale_is_malformed(self):
        for scale in ("1e-400", "9e400", "-1.0", "0", "0.0", "3.000001", "4", "0.5", '"2"', "null", "true", "[1]"):
            for kind in ("geometry", "snapshot"):
                value = '{"class": "V"}' if kind == "snapshot" else "[0.0]"
                documents = [raw('{"schema": 1, "records": [{"key": "k", "kind": "%s", "scale": %s, "value": %s}]}' % (kind, scale, value)) for _ in range(2)]
                self.differ(*documents, expect="scale")
        for scale in ("1", "2", "3", "2.0"):
            documents = [raw('{"schema": 1, "records": [{"key": "k", "kind": "geometry", "scale": %s, "value": [0.0]}]}' % scale) for _ in range(2)]
            self.same(*documents)
        scaled = lambda scale: raw('{"schema": 1, "records": [{"key": "k", "kind": "geometry", %s"value": [0.0]}]}' % scale)
        for golden, actual in (('"scale": 3, ', '"scale": 4, '), ('"scale": 3, ', '"scale": 2, '), ("", '"scale": 3, '), ('"scale": 3, ', ""), ("", '"scale": 0, ')):
            self.differ(scaled(golden), scaled(actual), "scale")

    def test_a_large_integer_is_exact(self):
        big = "1" + "0" * (compare.MAX_NUMBER_LENGTH - 1)
        self.same(*self.pair(big, big))
        self.differ(*self.pair(big, big[:-1] + "1"))
        self.differ(*self.pair(big, big[:-3] + "0.0"))
        for kind in ("color", "geometry"):
            self.differ(*self.pair(big, big[:-1] + "1", kind))

    def test_numbers_that_did_not_come_from_loads_fail_the_comparison(self):
        from decimal import Decimal
        number = lambda value: {"schema": 1, "records": [{"key": "k", "value": [value]}]}
        for golden, actual in ((Decimal("1e2000"), Decimal("3e2000")), (Decimal("1.0"), Decimal("1e2000")), (Decimal("-1e2000"), Decimal("1e2000"))):
            self.differ(number(golden), number(actual), "range")
        for value in (Decimal("NaN"), Decimal("Infinity"), Decimal("-Infinity"), Decimal("sNaN")):
            self.differ(number(value), number(value))
            self.differ(number(Decimal("1.0")), number(value))
        for value in (float("nan"), float("inf"), 1.5):
            self.differ(number(value), number(value), "binary float")
            self.differ(number(Decimal("1.5")), number(value), "binary float")

    def test_literals_that_are_not_json_numbers_are_unreadable(self):
        for literal in ("NaN", "Infinity", "-Infinity", "+1", "1.", ".5", "0x10", "1e", "--1"):
            with self.assertRaises(ValueError, msg=literal):
                compare.loads("[%s]" % literal)


class Duplicates(unittest.TestCase):
    def test_an_object_that_states_a_key_twice_is_unreadable(self):
        for text in ('{"a": 1, "a": 1}', '{"schema": 1, "records": [{"key": "k", "value": {"x": 2, "x": 1}}]}',
                     '{"schema": 1, "records": [], "records": [{"key": "k", "value": 1}]}'):
            with self.assertRaises(ValueError, msg=text):
                compare.loads(text)
        self.assertEqual(compare.loads('{"a": {"b": 1}, "c": {"b": 1}}'), {"a": {"b": 1}, "c": {"b": 1}})


class JpegRounding(Base):
    """Pixels decoded from a JPEG may differ by 2 steps of 255 (ADR-0303, ADR-0304)."""

    JPEG = b'let data = Data(base64Encoded: "/9j/4AAQSkZJRg")!'
    PNG = b'let data = Data(base64Encoded: "iVBORw0KGgoAAAANS")!'

    def fields(self, source=JPEG, probe="ImageIO/ImageSource/p"):
        return compare.jpeg_fields(probe, source)

    def judged(self, golden, actual, key="image_provider", kind=None, **options):
        return compare.compare_documents(doc(rec(key, golden, kind)), doc(rec(key, actual, kind)),
                                         jpeg=self.fields(**options))

    def passes(self, *args, **options):
        self.assertEqual(self.judged(*args, **options), [])

    def fails(self, *args, **options):
        self.assertTrue(self.judged(*args, **options), "the documents were judged equal")

    def test_bytes_pass_at_two_steps_and_fail_at_three(self):
        for actual in (98, 99, 100, 101, 102):
            self.passes([[100]], [[actual]])
        self.fails([[100]], [[97]])
        self.fails([[100]], [[103]])

    def test_components_pass_at_two_steps_and_fail_at_three(self):
        for kind in (None, "sample", "color"):
            self.passes([0.0], [2 / 255 - 1e-9], kind=kind)
            self.fails([0.0], [3 / 255], kind=kind)
            self.fails([1.0], [1 - 3 / 255], kind=kind)

    def test_every_listed_key_counts(self):
        for key in ("image_drawn", "thumbnail_provider", "thumbnail_drawn", "partial_provider", "retained_drawn",
                    "complete_provider", "frame_0_provider", "frame_12_drawn", "image_rows", "rows", "factor_16_rows"):
            self.passes([10], [12], key=key)
            self.fails([10], [13], key=key)

    def test_a_field_outside_the_list_is_exact(self):
        for key in ("image_layout", "count", "size", "rows_count", "image_provider_size", "input_frame_0_provider", "pixels"):
            self.fails([100], [101], key=key)

    def test_a_record_of_another_key_beside_a_pixel_record_is_exact(self):
        golden = doc(rec("image_provider", [100]), rec("image_layout", [4, 2, 8, 32, 16, 5, 5]))
        for index in range(7):
            layout = [4, 2, 8, 32, 16, 5, 5]
            layout[index] += 1
            differences = compare.compare_documents(golden, doc(rec("image_provider", [101]), rec("image_layout", layout)),
                                                    jpeg=self.fields())
            self.assertEqual(len(differences), 1, differences)
            self.assertIn('"image_layout".value[%d]' % index, differences[0])

    def test_orientation_and_color_space_are_exact(self):
        self.fails(1, 2, key="orientation")
        self.fails("kCGColorSpaceSRGB", "kCGColorSpaceDisplayP3", key="image_space")
        self.fails("kCGColorSpaceSRGB", "kCGColorSpaceDisplayP3")

    def test_a_wrong_color_fails(self):
        self.fails([[210, 60, 20, 255]], [[20, 60, 210, 255]])
        self.fails([[0.8, 0.2, 0.1, 1.0]], [[0.1, 0.2, 0.8, 1.0]], kind="sample")

    def test_a_picture_shifted_by_one_pixel_fails(self):
        row = [20, 20, 20, 255, 20, 20, 20, 255, 230, 230, 230, 255, 230, 230, 230, 255]
        self.fails([row], [row[4:] + row[-4:]], key="rows")
        self.fails([row], [row[:4] + row[:-4]], key="rows")

    def test_a_wrong_alpha_byte_and_another_size_fail(self):
        self.fails([[10, 20, 30, 255]], [[10, 20, 30, 0]])
        self.fails([[10, 20, 30]], [[10, 20, 30, 255]])
        self.fails([[1, 2], [3, 4]], [[1, 2]], key="rows")

    def test_only_bytes_and_numbers_of_the_same_type_are_loosened(self):
        self.fails([256], [257])
        self.fails([-1], [0])
        self.fails([255], [256])
        self.fails([1], [1.5])
        self.fails([1], [True])
        self.fails([True], [False])
        self.fails(["100"], ["101"])

    def test_the_envelope_is_exact(self):
        golden, actual = doc(rec("rows", [1], extra=1)), doc(rec("rows", [1], extra=2))
        self.assertTrue(compare.compare_documents(golden, actual, jpeg=self.fields()))

    def test_other_kinds_keep_their_rules(self):
        self.fails([1.0], [1.5], kind="geometry")
        view = {"class": "UIView", "alpha": 1.0}
        self.fails(view, {"class": "UIView", "alpha": 0.999}, kind="snapshot")

    def test_a_png_is_exact(self):
        self.fails([100], [101], source=self.PNG)

    def test_a_source_with_two_formats_has_no_field(self):
        for other in (self.PNG, b'let kept = "R0lGODlhAQABAA"', b'let kept = "UklGRiQAAABXRU"', b'let kept = "SUkqAAgAAAAAAA"',
                      b'let kept = "TU0AKgAAAAgAAA"', b'Data(base64Encoded: "Qk06AAAAAAAAADYAAAAoAAAA")',
                      b"Data(base64Encoded: other)", b"texts.compactMap(Data.init(base64Encoded:))",
                      b"[137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13]",
                      b"[66,77,58,0,0,0,0,0,0,0,54,0]", b"[73, 73, 42, 0, 8, 0, 0, 0, 1, 0, 0, 1]",
                      b"[0x4D, 0x4D, 0x00, 0x2A, 0, 0, 0, 8, 0, 1, 1, 0]", b'Data("P6 1 1 255 abc".utf8)'):
            self.fails([100], [101], source=self.JPEG + b"\n" + other)

    def test_a_picture_the_probe_makes_or_loads_leaves_no_field(self):
        for other in (b"let other = context.makeImage()!",
                      b"CGImage.init(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32)",
                      b"let other: CGImage? = .init(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32)",
                      b"CGImage(pngDataProviderSource: p, decode: nil)", b"CGDataProvider(data: d)",
                      b"UIGraphicsImageRenderer(size: size)", b"UIGraphicsBeginImageContext(size)", b"CIImage(color: c)",
                      b"context.fill(rect)", b"context.strokePath()", b'UIImage(named: "a")', b'UIImage(systemName: "a")',
                      b"Data(contentsOf: url)", b"Bundle.main"):
            self.fails([100], [101], source=self.JPEG + b"\n" + other)

    def test_a_source_without_a_base64_jpeg_has_no_field(self):
        for source in (b"", b'CGImageDestinationCreateWithData(d, "public.jpeg" as CFString, 1, nil)',
                       b'let name = "/9j/4AAQ"', b"let pixels: [UInt8] = [255, 216, 255]\ncontext.makeImage()",
                       b"let data = Data([255, 216, 255, 224])", b"[0xFF, 0xD8, 0xFF]"):
            self.fails([100], [101], source=source)

    def test_the_way_a_jpeg_probe_observes_its_picture_keeps_the_fields(self):
        observe = (b"let points = [(w/4, h/4), (3*w/4, h/4)]\nlet factors = [1, 2, 3, 4, 8, 16]\n"
                   b"let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: s, bitmapInfo: i)\n"
                   b"c.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))\nimage.dataProvider?.data")
        self.passes([100], [102], source=self.JPEG + b"\n" + observe)

    def test_a_transcode_counts_its_frames_only(self):
        probe = "ImageIO/ImageDestination/jpeg_to_png_nil"
        self.passes([100], [102], key="frame_0_provider", source=b"", probe=probe)
        self.fails([100], [103], key="frame_0_provider", source=b"", probe=probe)
        self.fails([100], [101], key="image_provider", source=b"", probe=probe)
        for other in ("ImageIO/ImageDestination/png_to_png_nil", "ImageIO/ImageSource/jpeg_to_png_nil"):
            self.fails([100], [101], key="frame_0_provider", source=b"", probe=other)

    def test_without_the_probe_nothing_is_loosened(self):
        self.differ(doc(rec("image_provider", [100])), doc(rec("image_provider", [101])))


if __name__ == "__main__":
    unittest.main()
