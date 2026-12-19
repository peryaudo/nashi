# SPDX-License-Identifier: Apache-2.0
"""Foundation fuzzer self-check. The formats are in README.md and ../minimize/README.md."""


import json
from datetime import datetime, timedelta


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


def edit(kind, **fields):
    return dict(fields, kind=kind)


ARRAY_EDITS = [edit("add", text="new:z"), edit("replace", index=1, text="new:z"), edit("remove", index=0)]

KEY_VALUE = [
    (op("kvcPath", text="z"), [value(["a", "z"])]),
    (op("kvcUndefined", text="z"), [value({"read": "undefined:missing", "hooks": ["set:missing:z", "get:missing"]})]),
    (op("kvcNilScalar", number=5), [value({"before": 5, "number": -1, "hooks": ["nil:number"]})]),
    (op("kvcOperators", text="x", items=[2, 4]), [value({
        "@count": 2, "@sum.self": 6, "@avg.self": 3, "@min.self": 2, "@max.self": 4,
        "@unionOfObjects.name": ["string:1:a", "string:1:x", "string:1:x", "string:1:b"],
        "@unionOfArrays.name": ["string:1:a", "string:1:x", "string:1:x", "string:1:b"],
        "@distinctUnionOfObjects.name": ["string:1:a", "string:1:b", "string:1:x"],
        "@distinctUnionOfArrays.name": ["string:1:a", "string:1:b", "string:1:x"],
        "@unionOfSets.name": ["string:1:a", "string:1:b", "string:1:x", "string:1:x"],
        "@distinctUnionOfSets.name": ["string:1:a", "string:1:b", "string:1:x"],
    })]),
    (op("kvoPath", initial=True, prior=False, edits=[
        edit("setPath", text="new:z"), edit("replaceLeaf", text="a"),
        edit("detached", text="detached"), edit("setLeaf", text="new:z")]), [
        change("leaf.name", new="a"), change("leaf.name", old="a", new="new:z"),
        change("leaf.name", old="new:z", new="a"), change("leaf.name", old="a", new="new:z"),
        value("new:z"),
    ]),
    (op("kvoDependent", initial=True, prior=True, edits=[edit("first", text="new:z"), edit("last", text="c")]), [
        change("combined", new="a:b"), change("combined", prior=True, old="a:b"),
        change("combined", old="a:b", new="new:z:b"),
        change("combined", prior=True, old="new:z:b"), change("combined", old="new:z:b", new="new:z:c"),
        value("new:z:c"),
    ]),
    (op("kvoArrayProxy", initial=True, prior=False, edits=ARRAY_EDITS), [
        change("items", new=["a", "b"]), change("items", 2, indexes=[2], new=["new:z"]),
        change("items", 4, indexes=[1], old=["b"], new=["new:z"]),
        change("items", 3, indexes=[0], old=["a"]), value(["new:z", "new:z"]),
    ]),
    (op("kvoArrayProxy", initial=False, prior=True, edits=ARRAY_EDITS), [
        change("items", 2, indexes=[2], prior=True), change("items", 2, indexes=[2], new=["new:z"]),
        change("items", 4, indexes=[1], prior=True, old=["b"]),
        change("items", 4, indexes=[1], old=["b"], new=["new:z"]),
        change("items", 3, indexes=[0], prior=True, old=["a"]),
        change("items", 3, indexes=[0], old=["a"]), value(["new:z", "new:z"]),
    ]),
    (op("kvoArrayProxy", initial=False, prior=False, edits=[
        edit("remove", index=1), edit("remove", index=0), edit("insert", index=0, text="x"),
        edit("insert", index=0, text="y")]), [
        change("items", 3, indexes=[1], old=["b"]), change("items", 3, indexes=[0], old=["a"]),
        change("items", 2, indexes=[0], new=["x"]), change("items", 2, indexes=[0], new=["y"]),
        value(["y", "x"]),
    ]),
    (op("kvoSetProxy", initial=True, prior=False, edits=[edit("add", text="new:z"), edit("remove", text="a")]), [
        change("tags", new=["string:1:a", "string:1:b"]),
        change("tags", 2, new=["string:5:new:z"]), change("tags", 3, old=["string:1:a"]),
        value(["string:1:b", "string:5:new:z"]),
    ]),
]
FIXED["cases"].append(check_case("keyValue", *(step for step, _ in KEY_VALUE)))
AFTER_OPS["keyValue"] = [expected for _, expected in KEY_VALUE]

# NSPredicate, NSSortDescriptor, NSCoding, NotificationCenter (A-O1),
# NSError, NSArray/NSDictionary/NSSet/NSString bridging, and Progress memos.
ARRAY_TOKEN = "array:[" + ",".join(TOKENS) + "]"
DICT_TOKEN = "dictionary:{" + ",".join(f"string:2:k{i}={item}" for i, item in enumerate(TOKENS)) + "}"
GRAPH_TOKEN = "dictionary:{string:5:items=" + ARRAY_TOKEN + ",string:7:entries=" + DICT_TOKEN + "}"
NOTIFICATION_TRACE = []
for index, payload in enumerate(TOKENS):
    NOTIFICATION_TRACE.append({"before": index})
    if index % 2 == 0:
        NOTIFICATION_TRACE.extend({"observer": observer, "name": "FuzzPost", "payload": payload}
                                  for observer in range(2))
    NOTIFICATION_TRACE.append({"after": index})


def progress_record(completed, fraction, children):
    return {"completed": completed, "fraction": fraction, "finished": completed == 2, "children": children}


ADDITIONAL = [
    (op("predicateEvaluate", items=[-1, 0, 2.5], number=0, option=0), [False, True, False]),
    (op("predicateEvaluate", items=[-1, 0, 2.5], number=0, option=1), [True, False, False]),
    (op("predicateEvaluate", items=[-1, 0, 2.5], number=0, option=2), [False, True, True]),
    (op("descriptorSort", items=[2, -1, 0.5, 2], option=0), ["number:-1", "number:0.5", "number:2", "number:2"]),
    (op("descriptorSort", items=[2, -1, 0.5, 2], option=1), ["number:2", "number:2", "number:0.5", "number:-1"]),
    (op("archiveRoundTrip", items=MIXED), {"original": GRAPH_TOKEN, "decoded": GRAPH_TOKEN}),
    (op("notificationPost", items=MIXED), NOTIFICATION_TRACE),
    (op("errorInfo", items=MIXED, text="é", number=-42),
     {"domain": "fuzz.é", "code": -42, "description": "é", "items": ARRAY_TOKEN}),
    (op("bridgeRoundTrip", items=MIXED, text="a😀"),
     {"array": ARRAY_TOKEN, "dictionary": DICT_TOKEN, "string": "string:3:a😀",
      "set": ["string:1:a", "string:1:b"]}),
    (op("progressTree", items=[2, 4]), [
        progress_record(0, 0.0, [0, 0]), progress_record(0, 0.25, [1, 0]),
        progress_record(0, 0.5, [1, 2]), progress_record(1, 0.75, [1, 4]),
        progress_record(2, 1.0, [2, 4]),
    ]),
]
FIXED["cases"].append(check_case("additional", *(step for step, _ in ADDITIONAL)))
AFTER_OPS["additional"] = [[value(expected)] for _, expected in ADDITIONAL]


# The serialization and formatter memos and the M1 value-type memos describe
# these operations. Use independent fixed results, including both wire formats.
VALUE_EXPERIMENTS = [
    (op("jsonRoundTrip", items=MIXED, option=0), {"original": ARRAY_TOKEN, "decoded": ARRAY_TOKEN}),
    (op("jsonRoundTrip", items=MIXED, option=1), {"original": ARRAY_TOKEN, "decoded": ARRAY_TOKEN}),
    (op("plistRoundTrip", items=["a", 2], option=0), {"original": "array:[string:1:a,number:2]", "decoded": "array:[string:1:a,number:2]"}),
    (op("plistRoundTrip", items=["a", 2], option=1), {"original": "array:[string:1:a,number:2]", "decoded": "array:[string:1:a,number:2]"}),
    (op("plistRoundTrip", items=[["a", -2.5], {"nested": [0, "b"]}], option=0),
     {"original": "array:[array:[string:1:a,number:-2.5],dictionary:{string:6:nested=array:[number:0,string:1:b]}]",
      "decoded": "array:[array:[string:1:a,number:-2.5],dictionary:{string:6:nested=array:[number:0,string:1:b]}]"}),
    (op("numberFormat", number=1250, digits=2, option=0), {"text": "1.25", "parsed": 1.25}),
    (op("numberFormat", number=-1256, digits=2, option=0), {"text": "-1.26", "parsed": -1.26}),
    # NumberFormatter: number_from_percent. ByteCountFormatter: small_counts_binary.
    # DateComponentsFormatter: string_time_interval_seventy_abbreviated.
    (op("numberFormat", number=250, digits=0, option=1), {"text": "25%", "parsed": 0.25}),
    (op("dateFormat", number=-307 * 86400, option=1), {"text": "2000-02-29T00:00:00", "parsed": -26524800.0}),
    (op("dateFormat", number=60, option=0), {"text": "2001-01-01 00:01:00", "parsed": 60.0}),
    (op("byteCountFormat", number=1, option=0), "1 byte"),
    (op("byteCountFormat", number=1024, option=1), "1 KB"),
    (op("durationFormat", number=70, option=1), "1m 10s"),
    (op("durationFormat", number=3601, option=0), "1:00:01"),
    (op("dateValue", number=60, amount=60), [60.0, 60.0, 978307320.0]),
    (op("dateComponents", fields=[2001, 1, 1, 0, 0]), {"valid": True, "date": 0.0}),
    (op("calendarValue", number=-86400, amount=1, option=1), [2001, 1, 1, 0, 0, 0]),
    (op("calendarValue", number=0, amount=0, option=0), [2001, 1, 1, 0, 0, 0]),
    (op("urlValue", text="item-1", option=0), ["https://example.com/root/item-1", "item-1", "https://example.com/root/item-1.txt"]),
    (op("urlComponents", text="/item 1", operand="a & b", option=0), ["https://example.com/item%201?q=a%20%26%20b", "/item 1"]),
    (op("dataValue", fields=[1], number=0), {"base64": "AQ==", "decoded": [1], "edited": [1, 0]}),
    (op("uuidValue", text="12345678-1234-5678-9abc-000000000001"), {"text": "12345678-1234-5678-9ABC-000000000001", "equal": True}),
    (op("indexPathValue", fields=[1, 1], number=0), [[1, 1], [1, 1, 0], [1, 1]]),
    (op("measurementValue", number=1000, option=0, unit=1), {"value": 100.0, "unit": "cm", "meters": 1.0}),
]
FIXED["cases"].append(check_case("valueExperiments", *(step for step, _ in VALUE_EXPERIMENTS)))
AFTER_OPS["valueExperiments"] = [[value(expected)] for _, expected in VALUE_EXPERIMENTS]


REFUSED = [
    op("jsonRoundTrip", items=[1], option=0),
    op("plistRoundTrip", items=[1, {"nested": [None]}], option=0),
    op("dateFormat", number=-315_360_001, option=0),
    op("dateFormat", number=315_360_001, option=0),
    op("durationFormat", number=1e100, option=0),
    op("numberFormat", number=True, digits=2, option=0),
    op("dataValue", number=1.5, fields=[1]),
    op("byteCountFormat", number=1, option=2),
    op("numberFormat", number=1, digits=4, option=0),
    op("calendarValue", number=0, amount=49, option=0),
    op("calendarValue", number=0, amount=1, option=4),
    op("dateComponents", fields=[2000, 13, 1, 0, 0]),
    op("dateComponents", fields=[2000, 2, 29]),
    op("urlValue", text="a//b", option=0),
    op("urlComponents", text="relative", operand="", option=0),
    op("dataValue", fields=[256], number=0),
    op("dataValue", fields=[1] * 33, number=0),
    op("uuidValue", text="invalid"),
    op("indexPathValue", fields=[-1], number=0),
    op("measurementValue", number=1, option=0, unit=3),

    op("predicateEvaluate", items=[1, "x"], number=0, option=0),
    op("predicateEvaluate", items=[1, 2], number=0, option=3),
    op("predicateEvaluate", items=[1, 2], number=True, option=0),
    op("descriptorSort", items=[1, 2], option=2),
    op("archiveRoundTrip", items=[1]),
    op("notificationPost", items=[True, 2]),
    op("errorInfo", items=MIXED, text="x", number=1_000_001),
    op("bridgeRoundTrip", items=MIXED),
    op("progressTree", items=[0, 2]),
    op("progressTree", items=[2, 3.5]),

    op("unknown"),
    op("kvcOperators", text="x", items=["bad", 2]),
    op("kvoPath", initial=True, edits=[edit("setPath", text="x")]),
    op("kvoPath", initial=False, prior=False, edits=[edit("detached", text="x")]),
    op("kvoDependent", initial=False, prior=False, edits=[]),
    op("kvoDependent", initial=False, prior=False, edits=[edit("first", text="x")] * 9),
    op("kvoArrayProxy", initial=False, prior=False, edits=[edit("insert", index=3, text="x")]),
    op("kvoArrayProxy", initial=False, prior=False, edits=[edit("remove", index=1), edit("remove", index=1)]),
    op("kvoArrayProxy", initial=False, prior=False, edits=[edit("replace", index=1.5, text="x")]),
    op("kvoArrayProxy", initial=False, prior=False, edits=[edit("insert", index=True, text="x")]),
    op("kvoSetProxy", initial=False, prior=False, edits=[edit("insert", index=0, text="x")]),
    op("kvcNilScalar", number=1_000_001),
    op("kvcNilScalar", number=True),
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


def verify_value_inputs(inputs):
    # Independent fields must vary, rather than merely yielding different
    # combinations of a handful of constants. Require broad numeric coverage
    # and specific calendar/rounding boundaries in the deterministic seed run.
    def values(name, field):
        return {step[field] for step in inputs[name]}

    def distinct(name, field, minimum):
        count = len({json.dumps(step[field], sort_keys=True) for step in inputs[name]})
        if count < minimum:
            return f"{name}.{field} has only {count} distinct inputs, expected at least {minimum}"
        return None

    for name, steps in inputs.items():
        if len(steps) != SEED_COUNT:
            yield f"{name} did not occur exactly once per generated seed"
        if name not in {"jsonRoundTrip", "plistRoundTrip"} and len({json.dumps(step, sort_keys=True) for step in steps}) < 100:
            yield f"{name} lacks distinct generated inputs"
    for name in ("numberFormat", "byteCountFormat", "durationFormat", "measurementValue", "dateValue", "dateFormat", "calendarValue"):
        numbers = values(name, "number")
        limit = 315_360_000 if name in {"dateValue", "dateFormat", "calendarValue"} else 1_000_000
        if (len(numbers) < 100 or any(type(n) is not int or abs(n) > limit for n in numbers)
                or min(numbers) > -limit * 0.9 or max(numbers) < limit * 0.9):
            yield f"{name} lacks broad signed numeric variation"
    for name in ("jsonRoundTrip", "plistRoundTrip", "numberFormat", "dateFormat", "byteCountFormat", "durationFormat", "urlValue", "urlComponents"):
        if values(name, "option") != {0, 1}:
            yield f"{name} lacks both formatting or construction options"
    if values("numberFormat", "digits") != {0, 1, 2, 3} or not any(
            step["option"] == 0 and step["digits"] < 3 and step["number"] % (10 ** (3 - step["digits"]))
            for step in inputs["numberFormat"]):
        yield "numberFormat lacks fraction digit variation or rounding inputs"
    for name in ("dateFormat", "calendarValue", "dateValue"):
        dates = {datetime(2001, 1, 1) + timedelta(seconds=n) for n in values(name, "number")}
        if not {(2, 29), (12, 31), (1, 1)} <= {(d.month, d.day) for d in dates}:
            yield f"{name} lacks leap-day and year-boundary inputs"
    if values("calendarValue", "option") != {0, 1, 2, 3} or len(values("calendarValue", "amount")) < 50:
        yield "calendarValue lacks component or amount variation"
    if not any(step["amount"] < 0 for step in inputs["calendarValue"]) or not any(step["amount"] > 0 for step in inputs["calendarValue"]):
        yield "calendarValue lacks both addition and subtraction"
    civil = {tuple(step["fields"]) for step in inputs["dateComponents"]}
    if (len(civil) < 100 or not {(2, 29), (12, 31)} <= {(m, d) for _, m, d, _, _ in civil}
            or any(len({fields[i] for fields in civil}) < minimum for i, minimum in enumerate((15, 12, 25, 24, 45)))):
        yield "dateComponents lacks civil date variation"
    for name, field, minimum in (("dateValue", "amount", 100), ("urlValue", "text", 100),
                                 ("urlComponents", "text", 100), ("urlComponents", "operand", 100),
                                 ("dataValue", "fields", 100), ("dataValue", "number", 100),
                                 ("uuidValue", "text", 100), ("indexPathValue", "fields", 100),
                                 ("indexPathValue", "number", 100)):
        problem = distinct(name, field, minimum)
        if problem:
            yield problem
    amounts = values("dateValue", "amount")
    if min(amounts) > -900_000 or max(amounts) < 900_000:
        yield "dateValue lacks broad signed interval variation"
    uuids = values("uuidValue", "text")
    if (not any(text != text.upper() for text in uuids) or not any(text != text.lower() for text in uuids)
            or any(len({text.replace("-", "").lower()[i] for text in uuids}) != 16 for i in range(32))):
        yield "uuidValue lacks both letter cases or variation at every hex position"
    if not any("/" in path for path in values("urlValue", "text")):
        yield "urlValue lacks nested relative paths"
    if not any("&" in q or "#" in q or "%" in q for q in values("urlComponents", "operand")):
        yield "urlComponents lacks query escaping inputs"
    for name, maximum in (("dataValue", 32), ("indexPathValue", 8)):
        lengths = {len(step["fields"]) for step in inputs[name]}
        if not {0, maximum} <= lengths or len(lengths) < maximum // 2:
            yield f"{name} lacks empty, maximum-length or varied lists"
    data_bytes = {byte for step in inputs["dataValue"] for byte in step["fields"]}
    if data_bytes != set(range(256)):
        yield "dataValue does not generate the full byte domain"
    indexes = {index for step in inputs["indexPathValue"] for index in step["fields"]}
    if len(indexes) < 100 or min(indexes) > 10_000 or max(indexes) < 990_000:
        yield "indexPathValue lacks broad index variation"
    if {(step["option"], step["unit"]) for step in inputs["measurementValue"]} != {(s, d) for s in range(3) for d in range(3)}:
        yield "measurementValue lacks source/destination unit combinations"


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
    additional_options = {"predicateEvaluate": set(), "descriptorSort": set()}
    value_names = {step["op"] for step, _ in VALUE_EXPERIMENTS}
    value_inputs = {name: [] for name in value_names}
    progress_totals = set()
    progress_sizes = set()
    error_codes = set()
    seen_boundaries = set()
    observation_options = {name: set() for name in ("kvoPath", "kvoDependent", "kvoArrayProxy", "kvoSetProxy")}
    edit_kinds = {name: set() for name in observation_options}
    edit_shapes = {name: set() for name in observation_options}
    array_indices = {kind: set() for kind in ("insert", "replace", "remove")}
    set_effects = set()
    scalar_inputs = set()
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
            if step["op"] in value_inputs:
                value_inputs[step["op"]].append(step)
            if step["op"] in observation_options:
                name = step["op"]
                observation_options[name].add((step["initial"], step["prior"]))
                edits = step["edits"]
                edit_kinds[name].update(entry["kind"] for entry in edits)
                edit_shapes[name].add(tuple(entry["kind"] for entry in edits))
                if name == "kvoArrayProxy":
                    for entry in edits:
                        if entry["kind"] in array_indices:
                            array_indices[entry["kind"]].add(entry["index"])
                if name == "kvoSetProxy":
                    members = {"a", "b"}
                    for entry in edits:
                        kind, member = entry["kind"], entry["text"]
                        set_effects.add((kind, member in members))
                        if kind == "add":
                            members.add(member)
                        else:
                            members.discard(member)
            if step["op"] == "kvcNilScalar":
                scalar_inputs.add(step["number"])
            if step["op"] == "kvcOperators":
                if len(items) != 2 or any(type(item) is not int or item % 2 or abs(item) > 8 for item in items):
                    yield f"{identifier} generated numbers outside the key-value operator domain"
            if step["op"] in additional_options:
                additional_options[step["op"]].add(step["option"])
            if step["op"] == "progressTree":
                progress_totals.update(items)
                progress_sizes.add(len(items))
                if not 2 <= len(items) <= 16 or any(type(item) is not int or item not in (2, 4, 8, 16) for item in items):
                    yield f"{identifier} has unsafe progress child totals"
            if step["op"] == "errorInfo":
                error_codes.add(step["number"])
            if step["op"] == "stringCompare":
                compare_options.add(step["option"])
        if not {"observe", "kvcSet", "kvcGet", "arrayAdd", "arrayGet", "stringUnit", "stringSet"} <= names:
            yield f"{identifier} lacks required operations"
        outcome = outcomes.get(identifier, {})
        if outcome.get("status") != "ok":
            yield f"{identifier} did not finish: {outcome.get('status')}"
        else:
            if 31 <= seed < 51 and repeat_outcomes.get(identifier) != outcome:
                yield f"{identifier} produced different results when run again"
            records = outcome.get("record", {}).get("value", [])
            for name in sorted(value_names):
                positions = [i for i, record in enumerate(records) if record == op(name)]
                if len(positions) != 1 or positions[0] + 1 >= len(records):
                    yield f"{identifier} lacks one result for {name}"
                    continue
                entry = records[positions[0] + 1]
                if set(entry) != {"value"} or entry["value"] is None:
                    yield f"{identifier} lacks a successful value for {name}: {entry!r}"
                    continue
                if name not in {"jsonRoundTrip", "plistRoundTrip"}:
                    continue
                result = entry["value"]
                if (not isinstance(result, dict) or set(result) != {"original", "decoded"}
                        or result["original"] != result["decoded"]):
                    yield f"{identifier} failed {name}: {result!r}"

    yield from verify_value_inputs(value_inputs)
    expected_mixed = {step["op"] for step, _ in EXTENDED
                      if "items" in step and not step["op"].startswith("number")}
    expected_mixed.update({"archiveRoundTrip", "notificationPost", "bridgeRoundTrip", "errorInfo"})
    if additional_options != {"predicateEvaluate": {0, 1, 2}, "descriptorSort": {0, 1}}:
        yield f"missing predicate or descriptor options: {additional_options}"
    if progress_totals != {2, 4, 8, 16} or progress_sizes != {2, 4, 8}:
        yield f"insufficient progress tree variation: {progress_totals}, {progress_sizes}"
    if not {-1_000_000, 0, 1_000_000} <= error_codes:
        yield f"missing error code boundaries: {error_codes}"
    if expected_mixed - mixed_names:
        yield f"operations without generated mixed graphs: {sorted(expected_mixed - mixed_names)}"
    for name, options in observation_options.items():
        if options != {(False, False), (False, True), (True, False), (True, True)}:
            yield f"{name} generated observation options: {sorted(options)}"
    expected_edits = {
        "kvoPath": {"setPath", "setLeaf", "replaceLeaf", "detached"},
        "kvoDependent": {"first", "last"},
        "kvoArrayProxy": {"add", "insert", "replace", "remove"},
        "kvoSetProxy": {"add", "remove"},
    }
    for name, expected in expected_edits.items():
        if edit_kinds[name] != expected:
            yield f"{name} generated edit kinds: {sorted(edit_kinds[name])}"
        if len(edit_shapes[name]) < 20 or len({len(shape) for shape in edit_shapes[name]}) < 3:
            yield f"{name} lacks varied edit counts and ordering"
    for kind, indexes in array_indices.items():
        if len(indexes) < 3 or 0 not in indexes:
            yield f"array {kind} generated indexes: {sorted(indexes)}"
    if set_effects != {("add", False), ("add", True), ("remove", False), ("remove", True)}:
        yield f"set edits lack present/absent combinations: {sorted(set_effects)}"
    if not {-1_000_000, 0, 1_000_000} <= scalar_inputs:
        yield f"scalar nil inputs lack boundary and zero values: {sorted(scalar_inputs)}"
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
