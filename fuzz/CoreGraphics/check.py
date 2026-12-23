# SPDX-License-Identifier: Apache-2.0
"""Self-check of the format 1 CoreGraphics generator and interpreter."""
import copy
import hashlib
import json

import fuzzlib

OPERATIONS = {
    "point": 4, "size": 4, "vector": 4, "rect": 8, "integerConstruct": 4,
    "rectBounds": 4, "rectContains": 10, "rectInset": 6, "rectOffset": 6,
    "rectUnion": 8, "rectIntersection": 8, "rectDivide": 5, "transform": 12,
    "transformConstruct": 3, "transformConcat": 12, "transformInvert": 6,
    "transformRotate": 7, "transformScale": 8, "transformTranslate": 8,
    "transformComponents": 6, "transformDecompose": 6, "pointApply": 8,
    "sizeApply": 8, "rectApply": 10,
}

PATH_OPERATIONS = {
    "pathMove": 8, "pathLine": 8, "pathQuad": 10, "pathCubic": 12, "pathClose": 0,
    "pathRect": 10, "pathArc": 12, "pathRelativeArc": 11, "pathTangentArc": 11,
    "pathTransform": 6, "pathQuery": 12,
}
# The set operations, each with the number of the cases of seeds 0...999 that have it.
SET_OPERATIONS = {
    "pathUnion": 268, "pathIntersection": 256, "pathSubtracting": 275, "pathSymmetricDifference": 265,
    "pathNormalized": 268, "pathIntersects": 253, "pathComponents": 265,
}
UNARY = {"pathNormalized", "pathComponents"}
# The operations that get no segment right after a close, and the number of the cases of
# seeds 0...999 in which that changes an operand.
REOPENING = set(SET_OPERATIONS)
REOPENED_CASES = 630
SEGMENTS = {"pathLine", "pathQuad", "pathCubic", "pathArc", "pathRelativeArc", "pathTangentArc"}


def reopens(ops):
    """Whether an operand of an operation marked `reopen` has a segment right after a close."""
    closed = current = kept = touched = False
    for operation in ops:
        name = operation["op"]
        if name in SEGMENTS:
            current = current or closed
            closed = False
        elif name == "pathMove":
            closed = False
        elif name in ("pathRect", "pathClose"):
            closed = True
        elif name == "pathKeep":
            kept, current, closed = current, False, False
        elif operation.get("reopen"):
            touched = touched or current or (name not in UNARY and kept)
    return touched
SECOND_PATH = {
    "pathMove", "pathLine", "pathQuad", "pathCubic", "pathClose", "pathRect", "pathArc", "pathRelativeArc",
}
# The geometry operations of seeds 0...999, as they were before path sequences
# were added to the cases; they stay what they were.
GEOMETRY_SHA256 = "5a773af0482d9c584eb88ae965f8b7b0209480d7833fb3eba19954e71ab3c0df"


def batch(ops):
    return {"fuzz": 1, "module": "CoreGraphics", "cases": [{"id": "fixed", "ops": ops}]}


def op(name, values):
    return {"op": name, "values": [str(value) for value in values]}


# The matrix and rectangle operations follow the Geometry and CGAffineTransform
# spec memos. These expectations exercise independent operations after reduction.
FIXED = [
    (op("pointApply", [2, 3, 1, 0, 0, 1, 4, 5]), [6, 8]),
    (op("sizeApply", [2, 3, 1, 0, 0, 1, 4, 5]), [2, 3]),
    (op("rectApply", [1, 2, 3, 4, 2, 0, 0, 2, 4, 5]), [6, 9, 6, 8]),
    (op("rectOffset", [1, 2, 3, 4, 5, -1]), [6, 1, 3, 4]),
    (op("rectContains", [1, 2, 3, 4, 1, 2, 3, 4, 4, 6]), [True, False]),
    (op("rectIntersection", [0, 0, 4, 4, 2, 2, 4, 4]), [[2, 2, 2, 2], True]),
    (op("transformInvert", [2, 0, 0, 4, 2, 4]), [0.5, 0, 0, 0.25, -1, -1]),
    # Oracle: CoreGraphics/CGAffineTransform/component_composition_7.
    (op("transformComponents", [2, 3, 0, 0, 10, 20]), [2, 0, 0, 3, 10, 20]),
    (op("integerConstruct", [-3, 0, 7, -2]), [[-3, 0], [-3, 0], [-3, 0], [-3, 0, 7, -2]]),
    (op("pointApply", [1e-150, 0, 1, 0, 0, 1, 0, 0]), [[1.636695, -499], 0]),
]
# Expectations of the CGPath spec memo: rectangles (U14), containment and its
# boundary (U45-U50), boxes of curves (U42).
IDENTITY = [1, 0, 0, 1, 0, 0]
SQUARE = op("pathRect", [0, 0, 10, 10] + IDENTITY)
SQUARE_ELEMENTS = [[0, 0, 0], [1, 10, 0], [1, 10, 10], [1, 0, 10], [4]]
PATH_FIXED = [
    (SQUARE, [0, 0]),
    (op("pathQuery", [5, 5, 20, 5, 10, 5, 5, 0.5, 5, 9, -3, -3]),
     [SQUARE_ELEMENTS, False, [0, 0], [0, 0, 10, 10], [0, 0, 10, 10],
      [[True, True], [False, False], "near", "near", [True, True], [False, False]]]),
    (SQUARE, [0, 0]),
    (op("pathQuery", [5, 5] * 6),
     [SQUARE_ELEMENTS * 2, False, [0, 0], [0, 0, 10, 10], [0, 0, 10, 10], [[True, False]] * 6]),
    (op("pathTransform", [2, 0, 0, 2, 1, 1]), [1, 1]),
    (op("pathMove", [0, 0] + IDENTITY), [0, 0]),
    (op("pathQuad", [50, 100, 100, 0] + IDENTITY), [100, 0]),
    (op("pathClose", []), [0, 0]),
]
CURVE = [
    (op("pathMove", [0, 0] + IDENTITY), [0, 0]),
    (op("pathQuad", [50, 100, 100, 0] + IDENTITY), [100, 0]),
    (op("pathQuery", [50, 25, 50, 75] * 3),
     [[[0, 0, 0], [2, 50, 100, 100, 0]], False, [100, 0], [0, 0, 100, 100], [0, 0, 100, 50],
      [[True, True], [False, False]] * 3]),
]
# A quarter turn as cos and sin give it leaves rounding noise, which is recorded as a plain number.
TURN = [6.123233995736766e-17, 1, -1, 6.123233995736766e-17, 0, 0]
NOISE = [
    (op("pathMove", [1, 0] + TURN), [0, 1]),
    (op("pathLine", [3, 0] + TURN), [0, 3]),
    (op("pathQuery", [5, 5] * 6),
     [[[0, 0, 1], [1, 0, 3]], False, [0, 3], [0, 1, 0, 2], [0, 1, 0, 2], [[False, False]] * 6]),
]


# Two squares that overlap in a quarter of each, and what each set operation gives
# on the grid of -87, -62 ... 88, by the set rules of the PathDerived spec memo (U36).
def grid(inside):
    values = range(-87, 89, 25)
    return [[inside(x, y)] * 2 for y in values for x in values]


def first(x, y):
    return 0 < x < 50 and 0 < y < 50


def second(x, y):
    return 25 < x < 75 and 25 < y < 75


def wedge(x, y):
    return -90 < x < 0 and -25 * x / 90 < y < 50 + 25 * x / 90


def region(inside, box):
    return [grid(inside), box, False]


SET_FIXED = [
    (op("pathRect", [0, 0, 50, 50] + IDENTITY), [0, 0]),
    (op("pathKeep", []), [0, 0]),
    (op("pathRect", [25, 25, 50, 50] + IDENTITY), [25, 25]),
    (op("pathUnion", [0]), region(lambda x, y: first(x, y) or second(x, y), [0, 0, 75, 75])),
    (op("pathIntersection", [1]), region(lambda x, y: first(x, y) and second(x, y), [25, 25, 25, 25])),
    (op("pathSubtracting", [0]), region(lambda x, y: first(x, y) and not second(x, y), [0, 0, 50, 50])),
    (op("pathSymmetricDifference", [0]), region(lambda x, y: first(x, y) != second(x, y), [0, 0, 75, 75])),
    (op("pathNormalized", [0]), region(second, [25, 25, 50, 50])),
    (op("pathComponents", [1]), region(second, [25, 25, 50, 50])),
    (op("pathIntersects", [0]), True),
    (op("pathKeep", []), [0, 0]),
    (op("pathRect", [-75, -75, 20, 20] + IDENTITY), [-75, -75]),
    (op("pathIntersects", [1]), False),
    # A point nearer to an edge than one unit is left out: (13, 13) here.
    (op("pathKeep", []), [0, 0]),
    (op("pathRect", [0, 0, 13.5, 20] + IDENTITY), [0, 0]),
    (op("pathNormalized", [0]), [["near" if (x, y) == (13, 13) else [False, False]
                                  for y in range(-87, 89, 25) for x in range(-87, 89, 25)],
                                 [0, 0, 13.5, 20], False]),
    # A line right after a rectangle's close. The raw path fills a wedge beside the square, from
    # its start through its last point to the line's end; a marked operation gets the line alone.
    (op("pathKeep", []), [0, 0]),
    (op("pathRect", [0, 0, 50, 50] + IDENTITY), [0, 0]),
    (op("pathLine", [-90, 25] + IDENTITY), [-90, 25]),
    ({**op("pathNormalized", [0]), "reopen": True}, region(first, [0, 0, 50, 50])),
    (op("pathNormalized", [0]), region(lambda x, y: first(x, y) or wedge(x, y), [-90, 0, 140, 50])),
    ({**op("pathComponents", [0]), "reopen": True}, region(first, [0, 0, 50, 50])),
    (op("pathComponents", [0]), region(lambda x, y: first(x, y) or wedge(x, y), [-90, 0, 140, 50])),
    (op("pathKeep", []), [0, 0]),
    ({**op("pathUnion", [0]), "reopen": True}, region(first, [0, 0, 50, 50])),
    (op("pathUnion", [0]), region(lambda x, y: first(x, y) or wedge(x, y), [-90, 0, 140, 50])),
    # A square inside the wedge alone, kept and met by the same path.
    (op("pathKeep", []), [0, 0]),
    (op("pathRect", [-40, 20, 10, 10] + IDENTITY), [-40, 20]),
    (op("pathKeep", []), [0, 0]),
    (op("pathRect", [0, 0, 50, 50] + IDENTITY), [0, 0]),
    (op("pathLine", [-90, 25] + IDENTITY), [-90, 25]),
    ({**op("pathIntersects", [0]), "reopen": True}, False),
    (op("pathIntersects", [0]), True),
]
TASKS = [
    {"seeds": (0, 1000)}, {"seeds": (31, 20)},
    {"batch": batch([operation for operation, _ in FIXED])},
    {"batch": batch([])},
] + [
    {"batch": batch([operation]), "refused": True}
    for operation in (
        op("pointApply", [1, 2]),
        op("rectBounds", ["NaN", 0, 0, 0]),
        op("rectBounds", ["Infinity", 0, 0, 0]),
        op("integerConstruct", [0.5, 0, 0, 0]),
        op("integerConstruct", [1e150, 0, 0, 0]),
        op("unknown", []),
        op("pathMove", [0, 0]),
        op("pathLine", ["NaN", 0] + IDENTITY),
        op("pathLine", [1e7, 0] + IDENTITY),
        op("pathArc", [0, 0, 1, 0, 1e5, 0] + IDENTITY),
        op("pathRelativeArc", [0, 0, 1, 0, 1e5] + IDENTITY),
        op("pathArc", [0, 0, 1, 0, 1, 2] + IDENTITY),
        op("pathKeep", [0]),
        op("pathUnion", []),
        op("pathUnion", [2]),
        op("pathIntersects", [0.5]),
    )
] + [
    {"batch": batch([operation for operation, _ in PATH_FIXED])},
    {"batch": batch([operation for operation, _ in CURVE])},
    {"batch": batch([operation for operation, _ in NOISE])},
    {"batch": batch([operation for operation, _ in SET_FIXED])},
]


def verify(answers):
    if len(answers) != len(TASKS):
        yield "incorrect number of task results"
        return
    generated, outcomes = answers[0]
    overlap, _ = answers[1]
    if generated["cases"][31:51] != overlap["cases"]:
        yield "overlapping seed ranges produced different cases"
    if len(generated["cases"]) != 1000 or len(outcomes) != 1000:
        yield "expected 1000 generated and executed cases"
    domain = {name: set() for name in OPERATIONS}
    path_names, path_results, element_types = set(), [], set()
    second_names = set()
    set_cases = dict.fromkeys(SET_OPERATIONS, 0)
    set_points = {name: [] for name in SET_OPERATIONS if name != "pathIntersects"}
    meetings = set()
    reopened = 0
    for case in generated["cases"]:
        names = [operation["op"] for operation in case["ops"]]
        geometry, rest = names[:len(OPERATIONS)], names[len(OPERATIONS):]
        if rest.count("pathKeep") != 1:
            yield f"{case['id']}: the set operations differ from README"
            continue
        keep = rest.index("pathKeep")
        drawing = [name for name in rest[:keep] if name not in UNARY]
        before, after = rest[len(drawing):keep], rest[keep + 1:]
        sets = [name for name in before + after if name in SET_OPERATIONS]
        second_path = [name for name in after if name not in SET_OPERATIONS]
        if (len(sets) != 2 or rest[:len(drawing)] != drawing or not set(before) <= UNARY or not second_path
                or after[:len(second_path)] != second_path or not set(second_path) <= set(PATH_OPERATIONS)):
            yield f"{case['id']}: the set operations differ from README"
            continue
        for name in set(sets):
            set_cases[name] += 1
        if any(operation.get("reopen", False) != (operation["op"] in REOPENING) for operation in case["ops"]):
            yield f"{case['id']}: the marked operations differ from README"
        reopened += reopens(case["ops"])
        if len(geometry) != len(OPERATIONS) or set(geometry) != set(OPERATIONS):
            yield f"{case['id']}: operation coverage differs from README"
            continue
        if not drawing or drawing[-1] != "pathQuery" or not set(drawing) <= set(PATH_OPERATIONS):
            yield f"{case['id']}: the path sequence differs from README"
            continue
        path_names.update(drawing)
        second_names.update(second_path)
        for operation in case["ops"][len(OPERATIONS):]:
            arity = 1 if operation["op"] in SET_OPERATIONS else PATH_OPERATIONS.get(operation["op"], 0)
            if len(operation["values"]) != arity:
                yield f"{operation['op']}: incorrect generated operand count"
        for operation in case["ops"][:len(OPERATIONS)]:
            name = operation["op"]
            numbers = [float(value) for value in operation["values"]]
            if len(numbers) != OPERATIONS[name]:
                yield f"{name}: incorrect generated operand count"
            domain[name].update(numbers)
        outcome = outcomes.get(case["id"], {})
        if outcome.get("status") != "ok":
            yield f"{case['id']}: interpreter did not finish"
        elif [entry["op"] for entry in outcome["record"]["value"]] != names:
            yield f"{case['id']}: missing or reordered operation results"
        else:
            for entry in outcome["record"]["value"]:
                if entry["op"] == "pathQuery":
                    element_types.update(element[0] for element in entry["value"][0])
                    path_results += entry["value"][5]
                elif entry["op"] == "pathIntersects":
                    meetings.add(entry["value"])
                elif entry["op"] in set_points:
                    set_points[entry["op"]] += entry["value"][0]
    geometry_ops = [case["ops"][:len(OPERATIONS)] for case in generated["cases"]]
    encoded = json.dumps(geometry_ops, separators=(",", ":"), sort_keys=True).encode()
    if hashlib.sha256(encoded).hexdigest() != GEOMETRY_SHA256:
        yield "the geometry operations of seeds 0...999 changed"
    if path_names != set(PATH_OPERATIONS):
        yield "not every path operation was generated"
    if second_names != SECOND_PATH:
        yield "the second paths did not generate the operations of README"
    if element_types != {0, 1, 2, 3, 4}:
        yield "not every element type was recorded"
    for wanted in ([True, True], [False, False], [True, False]):
        if wanted not in path_results:
            yield f"no contained point had the answers {wanted}"
    if path_results.count("near") * 10 > len(path_results):
        yield "more than a tenth of the points lay near an edge"
    if set_cases != SET_OPERATIONS:
        yield f"the shares of the set operations differ from README: {set_cases}"
    if reopened != REOPENED_CASES:
        yield f"the share of the reopened operands differs from README: {reopened}"
    if meetings != {True, False}:
        yield "intersects did not give both answers"
    for name, points in set_points.items():
        if not 0 < points.count("near") * 20 < len(points):
            yield f"{name}: not between none and a twentieth of the points lay near an edge"
        for wanted in ([True, True], [False, False]):
            if wanted not in points:
                yield f"{name}: no point had the answers {wanted}"
    for name, numbers in domain.items():
        if 0 not in numbers or not any(n < 0 for n in numbers) or not any(n > 0 for n in numbers):
            yield f"{name}: missing zero, negative or positive operands"
        if name != "integerConstruct" and (
            not any(0 < abs(n) < 1e-100 for n in numbers)
            or not any(abs(n) > 1e100 for n in numbers)
        ):
            yield f"{name}: missing extreme magnitudes"
    fixed = answers[2][1].get("fixed", {})
    expected = [{"op": operation["op"], "value": value} for operation, value in FIXED]
    if fixed.get("status") != "ok" or fixed["record"]["value"] != expected:
        yield "fixed geometry operations gave incorrect results"
    empty = answers[3][1].get("fixed", {})
    if empty.get("status") != "ok" or empty["record"]["value"] != []:
        yield "empty case did not record an empty result"
    for _, outcome in answers[4:-4]:
        if not outcome or "refused" not in outcome:
            yield "malformed operation was not refused"
    outcome = answers[-1][1].get("fixed", {})
    expected = [{"op": operation["op"], "value": value} for operation, value in SET_FIXED]
    if outcome.get("status") != "ok" or outcome["record"]["value"] != expected:
        yield "the fixed set operations gave incorrect results"
    else:
        planted = copy.deepcopy(outcome)
        union = next(entry for entry in planted["record"]["value"] if entry["op"] == "pathUnion")
        union["value"][0][0] = [True, True]
        if not fuzzlib.differences(outcome, planted):
            yield "the planted difference in the set operations was not found"
    for (_, outcomes), sequence, label in zip(answers[-4:-1], (PATH_FIXED, CURVE, NOISE), ("rectangle", "curve", "turned")):
        outcome = outcomes.get("fixed", {})
        expected = [{"op": operation["op"], "value": value} for operation, value in sequence]
        if outcome.get("status") != "ok" or outcome["record"]["value"] != expected:
            yield f"the fixed {label} path gave incorrect results"
            continue
        # A difference planted in a recorded element is found.
        planted = copy.deepcopy(outcome)
        query = next(entry for entry in planted["record"]["value"] if entry["op"] == "pathQuery")
        query["value"][0][1][1] += 0.001
        if fuzzlib.differences(outcome, outcome) or not fuzzlib.differences(outcome, planted):
            yield f"the planted difference in the {label} path was not found"
