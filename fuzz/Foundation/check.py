# SPDX-License-Identifier: Apache-2.0
"""Foundation fuzzer self-check. The formats are in README.md and ../minimize/README.md."""


import json


def op(name, **fields):
    return dict(fields, op=name)


def check_case(identifier, *ops):
    return {"id": identifier, "ops": list(ops)}


def batch(*cases):
    return {"fuzz": 1, "module": "Foundation", "cases": list(cases)}


def value(item):
    return {"value": item}


def observe(observer, **change):
    return dict(change, observer=observer, key="label", kind=1)


FIXED = batch(
    check_case("collections",
               op("arrayAdd", text="x"), op("arrayAdd", text="y"), op("arrayAdd", text="x"),
               op("arrayGet", index=1), op("arrayFind", text="x"), op("arrayRemove", text="x"),
               op("arrayGet", index=0), op("arrayFind", text="x"),
               op("arrayGet", index=-1), op("arrayGet", index=(1 << 63) - 1),
               op("dictSet", key="label", text="x"), op("dictSet", key="label", text="y"),
               op("dictGet", key="label"), op("dictRemove", key="label"), op("dictGet", key="label")),
    check_case("strings",
               op("stringSet", text="a😀"), op("stringAppend", text="b"), op("stringFind", text="b"),
               op("stringUnit", index=1), op("stringUnit", index=2), op("stringUnit", index=-1),
               op("stringUnit", index=(1 << 63) - 1), op("stringFind", text="")),
    check_case("observing",
               op("observe", id=0, key="label", initial=True, prior=True),
               op("kvcSet", key="other", text="z"), op("kvcSet", key="label", text="c"),
               op("unobserve", id=0, key="label"), op("kvcSet", key="label", text=None),
               op("kvcGet", key="label"), op("kvcGet", key="other"),
               op("observe", id=1, key="label", initial=False, prior=False),
               op("kvcSet", key="label", text="d"), op("kvcSet", key="label", text=None)),
    check_case("fresh", op("arrayGet", index=0), op("dictGet", key="label"),
               op("stringUnit", index=0), op("kvcGet", key="label")),
    check_case("empty"),
)

# NSArray.md (mutation and searching), NSDictionary.md (key lookup and mutation),
# NSString.md (UTF-16 and searching), and KVO goldens u5_initial_new_old, u6_prior_old_new,
# u7_optional_nil, b6_no_calls_after_removal and n2_set_value_for_key.
AFTER_OPS = {
    "collections": [[value(item)] for item in [1, 2, 3, "y", 0, 1, "y", None, None, None, 1, 1, "y", 0, None]],
    "strings": [[value(item)] for item in [3, 4, [3, 1], 0xD83D, 0xDE00, None, None, None]],
    "observing": [
        [observe(0, new="a")], [],
        [observe(0, prior=True, old="a"), observe(0, old="a", new="c")],
        [], [], [value(None)], [value("z")], [],
        [observe(1, old=None, new="d")], [observe(1, old="d", new=None)],
    ],
    "fresh": [[value(None)], [value(None)], [value(None)], [value("a")]],
    "empty": [],
}

REFUSED = [
    op("unknown"),
    op("arrayAdd"),
    op("kvcSet", key="label"),
    op("kvcGet", key="unknown"),
    op("observe", id=2, key="label", initial=True, prior=False),
    op("observe", id=0, key="label", initial=1, prior=False),
    op("arrayGet", index=True),
    op("arrayGet", index=1.5),
    op("stringUnit", index=1 << 63),
]

TASKS = [{"batch": FIXED}, {"seeds": (0, 100)}, {"seeds": (31, 20)}] + [
    {"batch": batch(check_case("invalid", invalid)), "refused": True} for invalid in REFUSED
]


def is_boundary(step):
    return ((step["op"] in ("arrayFind", "stringFind") and step["text"] == "")
            or (step["op"] == "kvcSet" and step["text"] is None)
            or (step["op"] in ("arrayGet", "stringUnit") and step["index"] != 0))


def verify(answers):
    if len(answers) != len(TASKS):
        yield f"expected {len(TASKS)} task results, got {len(answers)}"
        return

    _, outcomes = answers[0]
    for case in FIXED["cases"]:
        identifier = case["id"]
        expected = []
        for step, entries in zip(case["ops"], AFTER_OPS[identifier], strict=True):
            expected.extend([op(step["op"]), *entries])
        outcome = outcomes.get(identifier, {})
        if outcome.get("status") != "ok" or json.dumps(outcome.get("record", {}).get("value"), sort_keys=True) != json.dumps(expected, sort_keys=True):
            yield f"{identifier} expected {expected!r}, got {outcome!r}"

    generated, outcomes = answers[1]
    repeated, repeat_outcomes = answers[2]
    if repeated["cases"] != generated["cases"][31:51]:
        yield "overlapping seed ranges generated different cases"
    if len(generated["cases"]) != 100:
        yield "the generator did not produce 100 cases"
    if len({repr(case["ops"]) for case in generated["cases"]}) != 100:
        yield "different seeds produced identical sequences in the check range"
    for seed, case in enumerate(generated["cases"]):
        identifier, steps = case["id"], case["ops"]
        if identifier != f"s{seed}" or sum(map(is_boundary, steps)) != (seed % 5 == 4):
            yield f"incorrect seed or boundary operation count for seed {seed}"
        names = {step["op"] for step in steps}
        if not {"observe", "kvcSet", "kvcGet", "arrayAdd", "arrayGet", "stringUnit", "stringSet"} <= names:
            yield f"{identifier} lacks required operations"
        outcome = outcomes.get(identifier, {})
        if outcome.get("status") != "ok":
            yield f"{identifier} did not finish: {outcome.get('status')}"
        elif 31 <= seed < 51 and repeat_outcomes.get(identifier) != outcome:
            yield f"{identifier} produced different results when run again"

    for invalid, (_, outcome) in zip(REFUSED, answers[3:], strict=True):
        if not outcome or "NashiFuzz: unusable input:" not in outcome.get("refused", ""):
            yield f"the interpreter did not explicitly refuse {invalid!r}"
