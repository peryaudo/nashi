# SPDX-License-Identifier: Apache-2.0
"""Tests of the comparison rules (PROMPT.md §7.3). Every tolerance is tested on both sides of its
limit, so loosening or tightening a rule makes a test fail."""
import copy
import json
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import compare  # noqa: E402


def doc(*records):
    return compare.loads(json.dumps({"records": list(records)}))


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
        template = '{"records": [{"key": "k", "value": %s}]}'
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

    def test_non_finite_values(self):
        self.pair("NaN", "NaN", True)
        self.pair("Infinity", "Infinity", True)
        self.pair("-Infinity", "-Infinity", True)
        self.pair("Infinity", "-Infinity", False)
        self.pair("NaN", "0.0", False)
        self.pair("0.0", "NaN", False)
        self.pair("Infinity", "1e308", False)
        self.pair("1e308", "Infinity", False)
        self.pair("NaN", "Infinity", False)

    def test_tolerances_do_not_apply_inside_strings(self):
        self.value("0.5", "0.500001", same=False)


class Geometry(Base):
    def test_one_pixel_at_each_scale(self):
        for scale, inside, outside in ((1, 1.0, 1.000001), (2, 0.5, 0.500001), (3, 0.333333, 0.333334)):
            for sign in (1, -1):
                self.value([10, 20, 100, 50], [10, 20 + sign * inside, 100, 50], "geometry", scale=scale)
                self.value([10, 20, 100, 50], [10, 20 + sign * outside, 100, 50], "geometry", same=False, scale=scale)

    def test_every_component_is_checked(self):
        golden = [10.0, 20.0, 100.0, 50.0]
        for index in range(4):
            actual = list(golden)
            actual[index] += 1.5
            self.value(golden, actual, "geometry", same=False, scale=1)

    def test_objects_and_integers_are_geometry_too(self):
        self.value([100, 50.0], [100.0, 50], "geometry", scale=1)
        self.value({"x": 0, "y": 0, "width": 100, "height": 50}, {"x": 0, "y": 1, "width": 101, "height": 50}, "geometry", scale=1)
        self.value({"x": 0, "y": 0, "width": 100, "height": 50}, {"x": 0, "y": 2, "width": 100, "height": 50}, "geometry", same=False, scale=1)

    def test_without_a_scale_the_pixel_is_the_smallest_one(self):
        self.value([0, 0], [0, 0.333333], "geometry")
        self.value([0, 0], [0, 0.333334], "geometry", same=False)
        self.value([0, 0], [-0.333334, 0], "geometry", same=False)

    def test_scale_must_be_usable_and_agree(self):
        self.differ(doc(rec("k", [0, 0], "geometry", scale=0)), doc(rec("k", [0, 0], "geometry", scale=0)), "scale")
        self.differ(doc(rec("k", [0, 0], "geometry", scale=-2)), doc(rec("k", [0, 0], "geometry", scale=-2)), "scale")
        self.differ(doc(rec("k", [0, 0], "geometry", scale=True)), doc(rec("k", [0, 0], "geometry", scale=True)), "scale")
        self.differ(doc(rec("k", [0, 0], "geometry", scale=3)), doc(rec("k", [0, 0], "geometry", scale=1)), "scale")
        self.differ(doc(rec("k", [0, 0], "geometry", scale=3)), doc(rec("k", [0, 0], "geometry")), "scale")

    def test_the_result_cannot_choose_a_looser_scale(self):
        self.differ(doc(rec("k", [0, 0], "geometry", scale=3)), doc(rec("k", [0, 0.9], "geometry", scale=1)))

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
        self.value({"inside": [1, 0, 0, 1], "outside": [0, 0, 0, 0]}, {"inside": [0.995, 0, 0, 1], "outside": [0, 0.007, 0, 0]}, "sample")
        self.value({"inside": [1, 0, 0, 1], "outside": [0, 0, 0, 0]}, {"inside": [1, 0, 0, 1], "outside": [0, 0.01, 0, 0]}, "sample", same=False)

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
        self.differ(doc(a, a), doc(a), "keys")
        self.differ(doc(), doc(a), "keys")

    def test_two_empty_documents_agree(self):
        self.same(doc(), doc())

    def test_the_schema_must_agree_and_other_top_level_fields_are_ignored(self):
        def document(**fields):
            return dict(doc(rec("k", 1)), **fields)
        self.same(document(schema=1, screenshots=["a"], probe="x"), document(schema=1, screenshots=[], probe="y"))
        self.differ(document(schema=1), document(schema=2), "schema")
        self.differ(document(schema=1), document(), "schema")
        self.differ(document(), document(schema=1), "schema")

    def test_malformed_documents_never_pass(self):
        good = doc(rec("k", 1))
        for bad in ({}, {"records": {}}, {"records": [1]}, {"records": [{"key": "k"}]}, {"records": [{"value": 1}]},
                    {"records": [{"key": 1, "value": 1}]}, [], None, "records"):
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
        self.differ({"records": [{"key": "k", "value": deep_a}]}, {"records": [{"key": "k", "value": deep_b}]})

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


class Snapshots(Base):
    def snap(self, golden, actual, same=True, scale=2, expect=None):
        g, a = doc(rec("k", golden, "snapshot", scale=scale)), doc(rec("k", actual, "snapshot", scale=scale))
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


class NumbersOutOfRange(Base):
    def pair(self, golden, actual, kind="value"):
        return [raw('{"records": [{"key": "k", "kind": "%s", "value": [%s]}]}' % (kind, v)) for v in (golden, actual)]

    def test_a_difference_that_overflows_is_a_difference_not_a_crash(self):
        for kind in ("value", "color", "sample", "geometry", "snapshot"):
            for golden, actual in (("1e1000000", "3e1000000"), ("1.0", "1e1000000"), ("1e1000000", "1.0"), ("-9e999999", "9e999999")):
                if kind == "snapshot":
                    documents = [raw('{"records": [{"key": "k", "kind": "snapshot", "value": {"class": "V", "frame": [%s]}}]}' % v) for v in (golden, actual)]
                else:
                    documents = self.pair(golden, actual, kind)
                self.differ(*documents)

    def test_equal_huge_numbers_still_agree(self):
        self.same(*self.pair("1e999999", "1e999999"))
        self.same(*self.pair("1e-999999", "1e-999999"))

    def test_a_huge_difference_is_reported_briefly(self):
        differences = self.differ(*self.pair("1.0", "1e999999"))
        self.assertLess(max(len(d) for d in differences), 500)

    def test_a_tiny_scale_cannot_crash(self):
        documents = [raw('{"records": [{"key": "k", "kind": "geometry", "scale": 1e-999999, "value": [0.0]}]}') for _ in range(2)]
        compare.compare_documents(*documents)
        documents = [raw('{"records": [{"key": "k", "kind": "geometry", "scale": 1e-1000000, "value": [%s]}]}' % v) for v in ("0.0", "9e999999")]
        compare.compare_documents(*documents)

    def test_a_number_decimal_cannot_hold_is_a_value_error(self):
        for text in ('{"records": [{"key": "k", "value": 1e99999999999999999999}]}', '[1.5e-99999999999999999999]'):
            with self.assertRaises(ValueError):
                compare.loads(text)

    def test_system_font_sizes_out_of_range(self):
        golden = raw('{"records": [{"key": "k", "kind": "text", "value": {"lines": [], "width": 9e999999, "height": 1.0}}]}')
        actual = raw('{"records": [{"key": "k", "kind": "text", "value": {"lines": [], "width": -9e999999, "height": 1.0}}]}')
        self.differ(golden, actual, system_font=True)
        self.differ(golden, actual)


if __name__ == "__main__":
    unittest.main()
