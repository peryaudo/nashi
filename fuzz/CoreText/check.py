# SPDX-License-Identifier: Apache-2.0
"""Self-check of the format 1 CoreText generator and interpreter."""
import copy

import fuzzlib

# What every case measures once, after its font, its text and its width.
MEASURES = ["metrics", "line", "carets", "truncate", "truncate", "truncate", "frame", "suggest"]
# The reasons README states for leaving out a truncation.
SKIPPED = {
    "composed character at a start cut without a token",
    "run of blanks at a middle cut",
    "blank at the end at a middle cut",
}
BREAKS = {"\n", "\r\n", "\r", "\u2028", "\u2029"}


def batch(ops):
    return {"fuzz": 1, "module": "CoreText", "cases": [{"id": "fixed", "ops": ops}]}


def op(operation, **members):
    return {"op": operation, **members}


def font(name, size):
    return op("font", name=name, size=str(size))


def append(text):
    return op("append", text=text)


def truncate(kind, token, fraction):
    return op("truncate", type=kind, token=token, fraction=str(fraction))


# BIZ UDGothic at 20: 2048 units per em, ascender 1802, descender -246, a kana and the ellipsis one
# em wide (the font's own tables; the LineMeasure memo, U1 and U2).
ASCENT, DESCENT = 1802 * 20 / 2048, 246 * 20 / 2048


def bounds(location, length, width, glyphs):
    return {"range": [location, length], "width": width, "height": 20.0, "ascent": ASCENT, "descent": DESCENT,
            "leading": 0.0, "trailing": {"width": 0.0}, "glyphs": glyphs}


KANA = [font("BIZUDGothic-Regular", 20), append("\u3042\u3042\u3042\u3042"), op("width", value="50")]
FIXED = KANA + [
    op("metrics"),
    op("line"),
    op("frame", height="100"),
    op("suggest", height="10000"),
    truncate(1, "\u2026", 2),
    truncate(1, "\u2026", 0.1),
]
CARETS = [font("BIZUDGothic-Regular", 20), append("\u3042\u3042"), op("carets")]
LEFT_OUT = [
    font("BIZUDGothic-Regular", 20), append("e\u0301"), truncate(0, "", 0.5), truncate(2, "\u2026", 0.5),
    append("  "), append("a"), truncate(2, "\u2026", 0.5), font("LiberationSans", 20), append("\u3042"), op("line"),
]
BLANK_END = [font("BIZUDGothic-Regular", 20), append("ab "), truncate(2, "\u2026", 0.5)]

# A negative width reaches Core Text as given: a path's rectangle of it spans the same width, and a
# constraint of it fits no line.
NEGATIVE = KANA[:2] + [op("width", value="-50"), op("frame", height="100"), op("suggest", height="10000")]

REFUSED = [
    op("unknown"),
    font("Helvetica", 12),
    font("BIZUDGothic-Regular", "1e5"),
    op("width", value="NaN"),
    append("\t"),
    append("\U0002000B"),
    append("\u05D0"),
    append("\u0301"),
    append(" \u0301"),
    truncate(3, "", 0.5),
    truncate(1, "\t", 0.5),
    truncate(1, "", "Infinity"),
    op("frame", height="x"),
]

TASKS = [
    {"seeds": (0, 1000)}, {"seeds": (0, 1000)}, {"seeds": (31, 20)},
    {"batch": batch(FIXED)}, {"batch": batch(CARETS)}, {"batch": batch(LEFT_OUT)}, {"batch": batch(BLANK_END)},
    {"batch": batch([])}, {"batch": batch(NEGATIVE)},
] + [{"batch": batch([operation]), "refused": True} for operation in REFUSED]


def values(outcome):
    if outcome.get("status") != "ok":
        return None
    return [entry["value"] for entry in outcome["record"]["value"]]


def verify(answers):
    if len(answers) != len(TASKS):
        yield "incorrect number of task results"
        return
    (generated, outcomes), (again, repeated), (overlap, _) = answers[:3]
    if generated != again or outcomes != repeated:
        yield "a second run of the same seeds gave other records"
    if generated["cases"][31:51] != overlap["cases"]:
        yield "overlapping seed ranges produced different cases"
    if len(generated["cases"]) != 1000 or len(outcomes) != 1000:
        yield "expected 1000 generated and executed cases"
    fonts, texts, types, skipped, results, line_counts = set(), [], set(), set(), [], set()
    for case in generated["cases"]:
        names = [operation["op"] for operation in case["ops"]]
        appended = [operation["text"] for operation in case["ops"] if operation["op"] == "append"]
        if names != ["font"] + ["append"] * len(appended) + ["width"] + MEASURES:
            yield f"{case['id']}: the operations differ from README"
            continue
        fonts.add(case["ops"][0]["name"])
        texts += appended
        types.update((operation["type"], operation["token"] == "") for operation in case["ops"]
                     if operation["op"] == "truncate")
        record = values(outcomes.get(case["id"], {}))
        if record is None:
            yield f"{case['id']}: interpreter did not finish"
            continue
        for operation, value in zip(case["ops"], record):
            if isinstance(value, dict) and "skipped" in value:
                skipped.add(value["skipped"])
            elif operation["op"] == "truncate":
                results.append(value["result"])
            elif operation["op"] == "frame":
                line_counts.add(min(len(value["lines"]), 3))
    if len(fonts) != 4:
        yield "not every test font was generated"
    if not BREAKS <= set(texts):
        yield "not every line break was generated"
    for what, wanted in (("a space", " "), ("a combining mark", "e\u0301"), ("a wide character", "\u3042"),
                         ("an ideographic space", "\u3000")):
        if wanted not in texts:
            yield f"no text has {what}"
    if types != {(kind, empty) for kind in range(3) for empty in (True, False)}:
        yield "not every truncation type was generated with and without a token"
    if skipped != SKIPPED:
        yield f"the truncations left out differ from README: {skipped}"
    if set(results) != {True, False} or results.count(True) * 2 < len(results):
        yield "truncations did not mostly give a line, and sometimes none"
    if line_counts != {0, 1, 2, 3}:
        yield "frames did not have no, one, two and more lines"

    fixed = values(answers[3][1].get("fixed", {}))
    expected = [
        ["BIZUDGothic-Regular", 20.0], 4, 50.0,
        {"ascent": ASCENT, "descent": DESCENT, "leading": 0.0, "capHeight": 1567 * 20 / 2048,
         "xHeight": 1108 * 20 / 2048, "unitsPerEm": 2048},
        bounds(0, 4, 80.0, 4),
        {"lines": [dict(bounds(0, 2, 40.0, 2), origin=[0.0, 82.0]), dict(bounds(2, 2, 40.0, 2), origin=[0.0, 62.0])],
         "visible": [0, 4]},
        {"width": 40.0, "height": 41.0, "fit": [0, 4]},
    ]
    record = answers[3][1].get("fixed", {})
    if fixed is None or len(fixed) != len(FIXED) or fuzzlib.differences(
            {"status": "ok", "record": {"kind": "value", "value": expected}},
            {"status": "ok", "record": {"kind": "value", "value": fixed[:len(expected)]}}):
        yield "the fixed measurements are incorrect"
    elif (not fixed[-2]["result"] or fixed[-2]["bounds"] != fixed[4] or fixed[-1] != {"result": False}):
        yield "a truncation wider than the line or narrower than its token is incorrect"
    else:
        # A width off by more than a text measurement may be is found, and one within it is not.
        planted = copy.deepcopy(record)
        planted["record"]["value"][4]["value"]["width"] += 0.6
        within = copy.deepcopy(record)
        within["record"]["value"][4]["value"]["width"] += 0.4
        if not fuzzlib.differences(record, planted, "CoreText") or fuzzlib.differences(record, within, "CoreText"):
            yield "the planted difference in a width was not judged"

    carets = values(answers[4][1].get("fixed", {}))
    expected = {"offsets": [[0, 0], [20, 20], [40, 40]],
                "calls": [[0, 0, True], [20, 0, False], [20, 1, True], [40, 1, False]],
                "indexes": [0, 0, 0, 1, 2, 2]}
    if carets is None or carets[-1] != expected:
        yield "the fixed caret positions are incorrect"
    left_out = values(answers[5][1].get("fixed", {}))
    if left_out is None or [left_out[index].get("skipped") for index in (2, 6, 9)] != [
            "composed character at a start cut without a token", "run of blanks at a middle cut", "uncovered"] \
            or "result" not in left_out[3]:
        yield "the exclusions of the interpreter are incorrect"
    blank_end = values(answers[6][1].get("fixed", {}))
    if blank_end is None or blank_end[-1] != {"skipped": "blank at the end at a middle cut"}:
        yield "a blank at the end was not left out of a middle cut"
    empty = answers[7][1].get("fixed", {})
    if values(empty) != []:
        yield "an empty case did not record an empty result"
    negative = values(answers[8][1].get("fixed", {}))
    if negative is None or [line["range"] for line in negative[-2]["lines"]] != [[0, 2], [2, 2]] \
            or negative[-1] != {"width": 0.0, "height": 0.0, "fit": [0, 0]}:
        yield "a negative width did not reach the frame and the suggested size"
    for operation, (_, outcome) in zip(REFUSED, answers[9:]):
        if not outcome or "refused" not in outcome:
            yield f"a malformed operation was not refused: {operation}"
