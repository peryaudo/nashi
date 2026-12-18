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

SEED_COUNT = 200
INVENTORY = batch(dict(check_case("inventory"), operationInventory=True))
BOUNDARY_KINDS = {
    ("arrayFind", ""), ("stringFind", ""), ("kvcSet", None),
    ("arrayGet", -1), ("arrayGet", (1 << 63) - 1),
    ("stringUnit", -1), ("stringUnit", (1 << 63) - 1),
}

REFUSED_CASES = [check_case("invalid", invalid) for invalid in REFUSED] + [
    dict(check_case("invalid", op("arrayGet", index=0)), operationInventory=True),
    dict(check_case("invalid"), operationInventory=1),
]

TASKS = [{"batch": FIXED}, {"seeds": (0, SEED_COUNT)}, {"seeds": (31, 20)},
         {"batch": INVENTORY}] + [
    {"batch": batch(case), "refused": True} for case in REFUSED_CASES
]


def is_boundary(step):
    return ((step["op"] in ("arrayFind", "stringFind") and step["text"] == "")
            or (step["op"] == "kvcSet" and step["text"] is None)
            or (step["op"] in ("arrayGet", "stringUnit") and step["index"] != 0))


def boundary_kind(step):
    if is_boundary(step):
        return step["op"], step.get("index", step.get("text"))
    return None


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
    if len(generated["cases"]) != SEED_COUNT:
        yield f"the generator did not produce {SEED_COUNT} cases"
    if len({repr(case["ops"]) for case in generated["cases"]}) != SEED_COUNT:
        yield "different seeds produced identical sequences in the check range"
    seen_names = set()
    seen_boundaries = set()
    boundary_cases = 0
    for seed, case in enumerate(generated["cases"]):
        identifier, steps = case["id"], case["ops"]
        boundaries = [boundary_kind(step) for step in steps if is_boundary(step)]
        boundary_cases += bool(boundaries)
        seen_boundaries.update(boundaries)
        if identifier != f"s{seed}" or len(boundaries) != (seed % 5 == 4):
            yield f"incorrect seed or boundary operation count for seed {seed}"
        names = {step["op"] for step in steps}
        seen_names.update(names)
        if not {"observe", "kvcSet", "kvcGet", "arrayAdd", "arrayGet", "stringUnit", "stringSet"} <= names:
            yield f"{identifier} lacks required operations"
        outcome = outcomes.get(identifier, {})
        if outcome.get("status") != "ok":
            yield f"{identifier} did not finish: {outcome.get('status')}"
        elif 31 <= seed < 51 and repeat_outcomes.get(identifier) != outcome:
            yield f"{identifier} produced different results when run again"

    if boundary_cases * 5 != len(generated["cases"]):
        yield f"{boundary_cases} of {len(generated['cases'])} cases contain boundary inputs, expected 20 percent"
    for kind in sorted(BOUNDARY_KINDS - seen_boundaries, key=repr):
        yield f"no generated case contains boundary kind {kind!r}"
    for kind in sorted(seen_boundaries - BOUNDARY_KINDS, key=repr):
        yield f"unexpected generated boundary kind {kind!r}"

    _, inventory_outcomes = answers[3]
    inventory = inventory_outcomes.get("inventory", {})
    names = inventory.get("record", {}).get("value")
    if (inventory.get("status") != "ok" or not isinstance(names, list) or not names
            or not all(isinstance(name, str) for name in names) or len(set(names)) != len(names)):
        yield f"invalid interpreter operation inventory: {inventory!r}"
    else:
        for name in sorted(set(names) - seen_names):
            yield f"interpreter operation {name} is never generated in seeds 0...{SEED_COUNT - 1}"
        for name in sorted(seen_names - set(names)):
            yield f"generator produced unknown interpreter operation {name}"

    for invalid, (_, outcome) in zip(REFUSED_CASES, answers[4:], strict=True):
        if not outcome or "NashiFuzz: unusable input:" not in outcome.get("refused", ""):
            yield f"the interpreter did not explicitly refuse {invalid!r}"
