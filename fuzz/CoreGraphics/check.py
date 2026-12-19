# SPDX-License-Identifier: Apache-2.0
"""Self-check of the format 1 CoreGraphics generator and interpreter."""

OPERATIONS = {
    "point": 4, "size": 4, "vector": 4, "rect": 8, "integerConstruct": 4,
    "rectBounds": 4, "rectContains": 10, "rectInset": 6, "rectOffset": 6,
    "rectUnion": 8, "rectIntersection": 8, "rectDivide": 5, "transform": 12,
    "transformConstruct": 3, "transformConcat": 12, "transformInvert": 6,
    "transformRotate": 7, "transformScale": 8, "transformTranslate": 8,
    "transformComponents": 6, "transformDecompose": 6, "pointApply": 8,
    "sizeApply": 8, "rectApply": 10,
}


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
    )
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
    for case in generated["cases"]:
        names = [operation["op"] for operation in case["ops"]]
        if len(names) != len(OPERATIONS) or set(names) != set(OPERATIONS):
            yield f"{case['id']}: operation coverage differs from README"
            continue
        for operation in case["ops"]:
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
    for _, outcome in answers[4:]:
        if not outcome or "refused" not in outcome:
            yield "malformed operation was not refused"
