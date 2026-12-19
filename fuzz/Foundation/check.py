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

# Mixed graph, with distinct values so the order and resulting contents of
# mutations are observable. The expected results follow the collection and
# string API contracts in the linked README and the Decimal spec memo.
MIXED = ["b", 2, None, ["a"], {"x": 3}, "a"]
TOKENS = ["string:1:b", "number:2", "null", "array:[string:1:a]",
          "dictionary:{string:1:x=number:3}", "string:1:a"]
SORTED = sorted(TOKENS)
COPY_CHECKS = [True] * 5


def copy_result(count, mutable_count=0):
    return {"checks": COPY_CHECKS, "copyCount": count, "mutableCount": mutable_count,
            "originalCount": count, "equalAfterMutation": count == mutable_count}


EXTENDED = [
    (op("arrayRange", items=MIXED, offset=1, length=2), TOKENS[1:3]),
    (op("arrayReplace", items=MIXED, offset=1, length=2), [TOKENS[0], TOKENS[-1], *TOKENS[3:]]),
    (op("arrayEnumerate", items=MIXED), [f"{i}:{TOKENS[i]}" for i in reversed(range(6))]),
    (op("arraySort", items=MIXED), [SORTED, SORTED]),
    (op("arrayCopy", items=MIXED), copy_result(6, 7)),
    (op("dictionaryReplace", items=MIXED),
     "dictionary:{string:2:k0=string:1:a,string:2:k2=null,string:2:k3=array:[string:1:a],"
     "string:2:k4=dictionary:{string:1:x=number:3},string:2:k5=string:1:a}"),
    (op("dictionaryEnumerate", items=MIXED), [f"string:2:k{i}={token}" for i, token in enumerate(TOKENS)]),
    (op("dictionarySort", items=MIXED), SORTED),
    (op("dictionaryCopy", items=MIXED), copy_result(6)),
    (op("setReplace", items=MIXED), sorted(TOKENS[1:])),
    (op("setEnumerate", items=MIXED), SORTED),
    (op("setCopy", items=MIXED), copy_result(6)),
    (op("orderedRange", items=MIXED, offset=1, length=2), TOKENS[1:3]),
    (op("orderedReplace", items=MIXED, offset=1, length=2, operand="z"),
     [TOKENS[0], "string:1:z", *TOKENS[3:]]),
    (op("orderedEnumerate", items=MIXED), [f"{i}:{TOKENS[i]}" for i in reversed(range(6))]),
    (op("orderedSort", items=MIXED), [SORTED, SORTED]),
    (op("orderedCopy", items=MIXED), copy_result(6)),
    (op("indexRange", offset=3, length=2), [1, 2]),
    (op("indexReplace", offset=3, length=2), [4, 5, 6]),
    (op("indexEnumerate", offset=3, length=2), [[3, 2], [7, 1]]),
    (op("indexCopy", offset=3, length=2), copy_result(2)),
    (op("indexCopy", offset=3, length=0), copy_result(0)),
    (op("stringRange", text="a😀b", offset=1, length=1), "😀"),
    (op("stringReplace", text="a😀b", offset=1, length=1, operand="é"), {"immutable": "aéb", "mutable": "aéb"}),
    (op("stringCompare", text="a", operand="A", option=1), 0),
    (op("stringCompare", text="2", operand="10", option=2), -1),
    (op("stringCase", text="aBc"), ["abc", "ABC", "Abc"]),
    (op("stringComponents", text="a--b-", operand="-"), ["a", "", "b", ""]),
    (op("stringEnumerate", text="aé😀"), ["a", "é", "😀"]),
    (op("numberConvert", items=[3.5, 2]), {"integer": "3", "double": 3.5, "int8": 3, "uint8": 3, "bool": True, "text": "3.5"}),
    (op("numberCompare", items=[2, 2.0]), {"order": 0, "equal": True, "equalHash": True}),
    (op("numberCompare", items=[2, 3.5]), {"order": -1, "equal": False, "equalHash": True}),
    (op("decimalConvert", text="3.5"), {"integer": "3", "double": 3.5, "text": "3.5"}),
    (op("decimalCompare", text="3.5", operand="3.25"), 1),
    (op("decimalArithmetic", text="3.5", operand="2"),
     {"values": ["5.5", "1.5", "7", "1.75"], "decimals": ["5.5", "1.5", "7", "1.75"],
      "operandsBefore": ["3.5", "3.5", "2", "2"], "operandsAfter": ["3.5", "3.5", "2", "2"]}),
    (op("decimalArithmetic", text="1", operand="3"),
     {"values": ["4", "-2", "3", "0.33333333333333333333333333333333333333"],
      "decimals": ["4", "-2", "3", "0.33333333333333333333333333333333333333"],
      "operandsBefore": ["1", "1", "3", "3"], "operandsAfter": ["1", "1", "3", "3"]}),
]
FIXED["cases"].append(check_case("extended", *(step for step, _ in EXTENDED)))
AFTER_OPS["extended"] = [[value(expected)] for _, expected in EXTENDED]

# KVC O10–O16, U4–U5, S4 and KVO U12–U15 in the spec memos.
# Independent experiments record the complete callback sequence before the result.
def change(key, kind=1, **fields):
    return dict(fields, observer=0, key=key, kind=kind)


KEY_VALUE = [
    (op("kvcPath", text="z"), [value(["a", "z"])]),
    (op("kvcUndefined", text="z"), [value({"read": "undefined:missing", "hooks": ["set:missing:z", "get:missing"]})]),
    (op("kvcNilScalar"), [value({"number": -1, "hooks": ["nil:number"]})]),
    (op("kvcOperators", text="x", items=[2, 4]), [value({
        "@count": 2, "@sum.self": 6, "@avg.self": 3, "@min.self": 2, "@max.self": 4,
        "@unionOfObjects.name": ["string:1:a", "string:1:x", "string:1:x", "string:1:b"],
        "@unionOfArrays.name": ["string:1:a", "string:1:x", "string:1:x", "string:1:b"],
        "@distinctUnionOfObjects.name": ["string:1:a", "string:1:b", "string:1:x"],
        "@distinctUnionOfArrays.name": ["string:1:a", "string:1:b", "string:1:x"],
        "@unionOfSets.name": ["string:1:a", "string:1:b", "string:1:x", "string:1:x"],
        "@distinctUnionOfSets.name": ["string:1:a", "string:1:b", "string:1:x"],
    })]),
    (op("kvoPath", text="z", initial=True, prior=False), [
        change("leaf.name", new="a"), change("leaf.name", old="a", new="new:z"),
        change("leaf.name", old="new:z", new="a"), change("leaf.name", old="a", new="new:z"),
        value("new:z"),
    ]),
    (op("kvoDependent", text="z", initial=True, prior=True), [
        change("combined", new="a:b"), change("combined", prior=True, old="a:b"),
        change("combined", old="a:b", new="new:z:b"), value("new:z:b"),
    ]),
    (op("kvoArrayProxy", text="z", initial=True, prior=False), [
        change("items", new=["a", "b"]), change("items", 2, indexes=[2], new=["new:z"]),
        change("items", 4, indexes=[1], old=["b"], new=["new:z"]),
        change("items", 3, indexes=[0], old=["a"]), value(["new:z", "new:z"]),
    ]),
    (op("kvoArrayProxy", text="z", initial=False, prior=True), [
        change("items", 2, indexes=[2], prior=True), change("items", 2, indexes=[2], new=["new:z"]),
        change("items", 4, indexes=[1], prior=True, old=["b"]),
        change("items", 4, indexes=[1], old=["b"], new=["new:z"]),
        change("items", 3, indexes=[0], prior=True, old=["a"]),
        change("items", 3, indexes=[0], old=["a"]), value(["new:z", "new:z"]),
    ]),
    (op("kvoSetProxy", text="z", initial=True, prior=False), [
        change("tags", new=["string:1:a", "string:1:b"]),
        change("tags", 2, new=["string:5:new:z"]), change("tags", 3, old=["string:1:a"]),
        value(["string:1:b", "string:5:new:z"]),
    ]),
]
FIXED["cases"].append(check_case("keyValue", *(step for step, _ in KEY_VALUE)))
AFTER_OPS["keyValue"] = [expected for _, expected in KEY_VALUE]

REFUSED = [
    op("unknown"),
    op("kvcOperators", text="x", items=["bad", 2]),
    op("kvoPath", text="x", initial=True),
    op("kvcPath"),
    op("arrayRange", items=MIXED, offset=-1, length=1),
    op("arrayRange", items=MIXED, offset=0, length=1 << 63),
    op("arraySort", items=[True, 2]),
    op("numberConvert", items=["1", 2]),
    op("numberConvert", items=[1e100, 2]),
    op("numberConvert", items=[1_000_001, 2]),
    op("stringCompare", text="a", operand="b", option=3),
    op("decimalConvert", text="NaN"),
    op("decimalArithmetic", text="1", operand="0"),
    op("decimalConvert", text="1e999999999"),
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
    mixed_names = set()
    compare_options = set()
    seen_boundaries = set()
    observation_options = {name: set() for name in ("kvoPath", "kvoDependent", "kvoArrayProxy", "kvoSetProxy")}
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
        for step in steps:
            items = step.get("items", [])
            kinds = {type(item) for item in items}
            if {str, int, float, type(None), list, dict} <= kinds:
                mixed_names.add(step["op"])
            if step["op"] in observation_options:
                observation_options[step["op"]].add((step["initial"], step["prior"]))
            if step["op"] == "kvcOperators":
                if len(items) != 2 or any(type(item) is not int or item % 2 or abs(item) > 8 for item in items):
                    yield f"{identifier} generated numbers outside the key-value operator domain"
            if step["op"] == "stringCompare":
                compare_options.add(step["option"])
        if not {"observe", "kvcSet", "kvcGet", "arrayAdd", "arrayGet", "stringUnit", "stringSet"} <= names:
            yield f"{identifier} lacks required operations"
        outcome = outcomes.get(identifier, {})
        if outcome.get("status") != "ok":
            yield f"{identifier} did not finish: {outcome.get('status')}"
        elif 31 <= seed < 51 and repeat_outcomes.get(identifier) != outcome:
            yield f"{identifier} produced different results when run again"

    expected_mixed = {step["op"] for step, _ in EXTENDED
                      if "items" in step and not step["op"].startswith("number")}
    if expected_mixed - mixed_names:
        yield f"operations without generated mixed graphs: {sorted(expected_mixed - mixed_names)}"
    for name, options in observation_options.items():
        if options != {(False, False), (False, True), (True, False), (True, True)}:
            yield f"{name} generated observation options: {sorted(options)}"
    if compare_options != {0, 1, 2}:
        yield f"generated string comparison options: {sorted(compare_options)}"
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
        fixed_names = {step["op"] for case in FIXED["cases"] for step in case["ops"]}
        for name in sorted(set(names) - fixed_names):
            yield f"interpreter operation {name} lacks a fixed expected result"
        for name in sorted(set(names) - seen_names):
            yield f"interpreter operation {name} is never generated in seeds 0...{SEED_COUNT - 1}"
        for name in sorted(seen_names - set(names)):
            yield f"generator produced unknown interpreter operation {name}"

    for invalid, (_, outcome) in zip(REFUSED_CASES, answers[4:], strict=True):
        if not outcome or "NashiFuzz: unusable input:" not in outcome.get("refused", ""):
            yield f"the interpreter did not explicitly refuse {invalid!r}"
