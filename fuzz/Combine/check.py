# SPDX-License-Identifier: Apache-2.0
"""The self-check of the Combine fuzzer, run by `tools/conform --fuzz Combine --check` and so by
`make check`. No oracle judges the generator or the interpreter, so this file holds them to what
fuzz/Combine/README.md says: `TASKS` is what the one build is to generate and run, and `verify`
says what is wrong with what came back.

The fixed cases use only behavior of Combine that the public probes of the conformance tree have
goldens for; what they test is the interpreter (that it builds the chain it is told to and plays
the events in order), not Combine.
"""
INT_MAX = 2 ** 63 - 1
INT_MIN = -2 ** 63
SMALL = 20
SEEDS = 1000
OPERATORS = (
    "map", "scale", "filter", "compactMap", "tryMap", "removeDuplicates", "dropFirst", "dropWhile", "prefix", "prefixWhile",
    "first", "firstWhere", "last", "lastWhere", "outputAt", "count", "min", "max", "reduce", "scan", "replaceEmpty",
    "replaceError", "catch", "append", "prepend", "collect", "flatMap", "buffer", "retry", "allSatisfy", "contains", "merge",
    "zip", "combineLatest",
)
EVENTS = ("subscribe", "send", "finish", "fail", "request", "cancel")
# The most a count may be in a valid case, and the least, by operator.
VALID_COUNTS = {"prefix": (1, 3), "dropFirst": (1, 3), "outputAt": (0, 3), "collect": (1, 3), "flatMap": (1, 2), "buffer": (1, 3), "retry": (0, 2)}


def op(name, **fields):
    return dict(fields, op="operator", name=name)


def send(value, to=None):
    return {"op": "send", "value": value} if to is None else {"op": "send", "value": value, "to": to}


FINISH, CANCEL, SUBSCRIBE = {"op": "finish"}, {"op": "cancel"}, {"op": "subscribe"}

# (name, operations, the log the interpreter records)
FIXED = [
    ("plain", [send(1), send(2), FINISH],
     ["subscription", "> send", "value 1", "> send", "value 2", "> finish", "finished"]),
    ("chain_in_order", [op("map", k=3), op("scale", k=2), send(1)],
     ["subscription", "> send", "value 8"]),
    ("chain_other_order", [op("scale", k=2), op("map", k=3), send(1)],
     ["subscription", "> send", "value 5"]),
    ("filter_lt", [op("filter", pred="lt", k=3), send(1), send(5), send(2)],
     ["subscription", "> send", "value 1", "> send", "> send", "value 2"]),
    ("filter_even", [op("filter", pred="even"), send(1), send(4), send(-2)],
     ["subscription", "> send", "> send", "value 4", "> send", "value -2"]),
    ("demand_initial", [{"op": "demand", "initial": 1, "each": 0}, send(1), send(2), {"op": "request", "count": 1}, send(3)],
     ["subscription", "> send", "value 1", "> send", "> request", "> send", "value 3"]),
    ("demand_none", [{"op": "demand", "initial": 0}, send(1), {"op": "request"}, send(2)],
     ["subscription", "> send", "> request", "> send", "value 2"]),
    ("demand_each", [{"op": "demand", "initial": 1, "each": 1}, send(1), send(2), send(3)],
     ["subscription", "> send", "value 1", "> send", "value 2", "> send", "value 3"]),
    ("failure", [send(1), {"op": "fail", "code": 4}],
     ["subscription", "> send", "value 1", "> fail", "failure 4"]),
    ("catch", [op("catch", k=1), {"op": "fail", "code": 4}],
     ["subscription", "> fail", "value 5", "finished"]),
    ("try_map", [op("tryMap", pred="lt", k=0, code=2), send(1), send(-1)],
     ["subscription", "> send", "value 1", "> send", "failure 2"]),
    ("subscribe_later", [send(1), SUBSCRIBE, send(2)],
     ["> send", "> subscribe", "subscription", "> send", "value 2"]),
    ("cancel", [send(1), CANCEL, send(2)],
     ["subscription", "> send", "value 1", "> cancel", "> send"]),
    ("current", [{"op": "source", "kind": "current", "value": 7}, send(8)],
     ["subscription", "value 7", "> send", "value 8"]),
    ("prefix", [op("prefix", count=1), send(1), send(2)],
     ["subscription", "> send", "value 1", "finished", "> send"]),
    ("collect", [op("collect"), send(1), send(2), send(3), FINISH],
     ["subscription", "> send", "> send", "> send", "> finish", "value 6", "finished"]),
    ("reduce", [op("reduce", k=10), send(1), send(2), FINISH],
     ["subscription", "> send", "> send", "> finish", "value 13", "finished"]),
    ("append", [op("append", values=[9]), send(1), FINISH],
     ["subscription", "> send", "value 1", "> finish", "value 9", "finished"]),
    ("merge_side", [op("merge", side=1), send(1), send(5, to=1), send(6, to=2)],
     ["subscription", "> send", "value 1", "> send", "value 5", "> send"]),
    ("wrapping", [op("map", k=1), send(INT_MAX)],
     ["subscription", "> send", "value %d" % INT_MIN]),
    ("no_operations", [], ["subscription"]),
]

TASKS = [
    {"seeds": (0, SEEDS)},
    {"seeds": (0, SEEDS)},
    {"seeds": (SEEDS - 7, 14)},
    {"batch": {"fuzz": 1, "module": "Combine", "cases": [{"id": name, "ops": ops} for name, ops, _ in FIXED]}},
    {"batch": {"fuzz": 1, "module": "Combine", "cases": [{"id": "unknown_operator", "ops": [op("noSuchOperator")]}]}, "refused": True},
    {"batch": {"fuzz": 1, "module": "Combine", "cases": [{"id": "unknown_operation", "ops": [{"op": "noSuchOperation"}]}]}, "refused": True},
]


def numbers(value):
    """Every integer below a value of a case, the seed apart."""
    if type(value) is int:
        yield value
    elif isinstance(value, list):
        for element in value:
            yield from numbers(element)
    elif isinstance(value, dict):
        for key, member in value.items():
            if key != "seed":
                yield from numbers(member)


def beyond_valid(case):
    """What a case holds that README.md ("Valid and boundary cases") keeps out of a valid one."""
    found = []
    ops = case["ops"]
    for item in ops:
        kind, name = item["op"], item.get("name")
        if kind == "subscribe":
            found.append("an explicit subscribe")
        if kind == "demand" and (item.get("initial") == 0 or not 1 <= item.get("initial", 1) <= 4 or not 0 <= item.get("each", 0) <= 2):
            found.append("a demand outside 1...4 and 0...2")
        if kind == "operator" and "count" in item:
            least, most = VALID_COUNTS.get(name, (1, 0))
            if not least <= item["count"] <= most:
                found.append("a count of %s outside its valid range" % name)
        if "values" in item and not 1 <= len(item["values"]) <= 3:
            found.append("an array of %d values" % len(item["values"]))
        if kind == "request" and "count" in item and not 1 <= item["count"] <= 3:
            found.append("a request of %d" % item["count"])
    if any(abs(number) > SMALL for number in numbers(ops)):
        found.append("a number beyond %d" % SMALL)
    ends = [index for index, item in enumerate(ops) if item["op"] == "cancel" or (item["op"] in ("finish", "fail") and "to" not in item)]
    if ends and ends[0] != len(ops) - 1:
        found.append("an event after the end or after a cancel")
    return found


def excluded(case):
    """What a case holds that the exclusion rules at the head of Generator.swift keep out of every case."""
    found = []
    names = [item.get("name") for item in case["ops"] if item["op"] == "operator"]
    for item in case["ops"]:
        name = item.get("name")
        if item["op"] == "demand" and (item.get("initial", 0) < 0 or item.get("each", 0) < 0):
            found.append("X1: a demand below zero")
        if item["op"] == "request" and item.get("count", 0) < 0:
            found.append("X1: a request below zero")
        if item["op"] == "operator" and item.get("count", 0) < 0:
            found.append("X2 or X5: a count of %s below zero" % name)
        if name == "outputAt" and item.get("count", 0) > INT_MAX - 2:
            found.append("X3: an index of outputAt above the greatest Int less two")
        if item["op"] == "request" and item.get("count") == 0 and ("flatMap" in names or "catch" in names):
            found.append("X4: a request of zero through flatMap or catch")
    return found


def verify(answers):
    problems = []
    (first, outcomes), (second, _), (third, _), (fixed, logs), unknown_operator, unknown_operation = answers

    # The generator: deterministic, a case by its seed alone, one seed in five a boundary case.
    if first != second:
        problems.append("the generator gave other cases for the seeds 0...%d the second time" % (SEEDS - 1))
    by_id = {case["id"]: case for case in first["cases"]}
    if len(first["cases"]) != SEEDS or len(third["cases"]) != 14:
        problems.append("the generator gave %d and %d cases for %d and 14 seeds" % (len(first["cases"]), len(third["cases"]), SEEDS))
    for case in third["cases"]:
        if case["id"] in by_id and case != by_id[case["id"]]:
            problems.append("the case %s depends on the range it was generated in" % case["id"])
    boundary = 0
    seen = set()
    for number, case in enumerate(first["cases"] + third["cases"][7:]):
        if case.get("id") != "s%d" % number or case.get("seed") != number or case.get("class") != ("boundary" if number % 5 == 4 else "valid"):
            problems.append("the case of the seed %d is %r of the class %r" % (number, case.get("id"), case.get("class")))
            continue
        beyond = beyond_valid(case)
        boundary += case["class"] == "boundary" and number < SEEDS
        if (case["class"] == "boundary") != bool(beyond):
            problems.append("the %s case %s holds %s" % (case["class"], case["id"], "; ".join(beyond) or "nothing a valid case does not hold"))
        problems += ["the case %s breaks an exclusion rule: %s" % (case["id"], rule) for rule in excluded(case)]
        seen.update(item["name"] if item["op"] == "operator" else item["op"] for item in case["ops"])
    if boundary * 5 != SEEDS:
        problems.append("%d of %d cases are boundary cases, not one in five" % (boundary, SEEDS))
    for name in OPERATORS + EVENTS + ("source", "demand"):
        if name not in seen:
            problems.append("no case of %d seeds holds %s" % (SEEDS, name))
    for name in sorted(seen - set(OPERATORS + EVENTS + ("source", "demand"))):
        problems.append("the generator made %s, which README.md does not list" % name)
    if set(outcomes) != set(by_id):
        problems.append("the interpreter gave no outcome for %d generated cases" % len(set(by_id) - set(outcomes)))

    # The interpreter: the fixed cases, and a batch it cannot run.
    for name, _, expected in FIXED:
        outcome = logs.get(name)
        if outcome != {"status": "ok", "record": {"kind": "value", "value": expected}}:
            problems.append("the fixed case %s gave %r, not the log %r" % (name, outcome, expected))
    for what, (_, answer) in (("operator", unknown_operator), ("operation", unknown_operation)):
        if not isinstance(answer, dict) or "refused its input" not in answer.get("refused", ""):
            problems.append("the interpreter did not refuse a batch with an unknown %s: %r" % (what, answer))
    return problems[:50]
