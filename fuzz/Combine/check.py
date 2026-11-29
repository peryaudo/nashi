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


def request(count=None):
    return {"op": "request"} if count is None else {"op": "request", "count": count}


def event(operation, **fields):
    return dict(fields, op=operation)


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
    ("subscribe_twice", [SUBSCRIBE, send(1), SUBSCRIBE, send(2)],
     ["> subscribe", "subscription", "> send", "value 1", "> subscribe", "> send", "value 2"]),
    ("after_finish", [send(1), FINISH, send(2), request(1), CANCEL],
     ["subscription", "> send", "value 1", "> finish", "finished", "> send", "> request", "> cancel"]),
    ("buffer_drop_newest", [event("demand", initial=0), op("buffer", count=2, prefetch="byRequest", whenFull="dropNewest"),
                            send(1), send(2), send(3), request()],
     ["subscription", "> send", "> send", "> send", "> request", "value 1", "value 2"]),
    ("buffer_drop_oldest", [event("demand", initial=0), op("buffer", count=2, prefetch="byRequest", whenFull="dropOldest"),
                            send(1), send(2), send(3), request()],
     ["subscription", "> send", "> send", "> send", "> request", "value 2", "value 3"]),
    ("buffer_keep_full", [event("demand", initial=0), op("buffer", count=2, prefetch="keepFull", whenFull="dropOldest"),
                          send(1), send(2), send(3), request()],
     ["subscription", "> send", "> send", "> send", "> request", "value 1", "value 2"]),
    ("buffer_members_absent", [event("demand", initial=0), op("buffer", count=2), send(1), send(2), send(3), request()],
     ["subscription", "> send", "> send", "> send", "> request", "value 1", "value 2"]),
]

# Batches the interpreter must refuse: (what is unknown in it, operations).
REFUSED = [
    ("operator", [op("noSuchOperator")]),
    ("operation", [{"op": "noSuchOperation"}]),
    ("prefetch", [op("buffer", count=2, prefetch="noSuchPrefetch", whenFull="dropNewest")]),
    ("whenFull", [op("buffer", count=2, prefetch="keepFull", whenFull="noSuchWhenFull")]),
    ("predicate", [op("filter", pred="noSuchPredicate")]),
    ("source", [event("source", kind="noSuchSource")]),
]

# What the simulator did with a demand of zero (README.md, "A demand of zero"): the cases of the
# seeds 0 to 999 as the generator then made them that held a request of zero, or a collect or a
# flatMap with a count of zero, each with whether it ended the simulator's host.
TRIAL = [
    ("s54", True, [event("demand", each=1, initial=3), op("tryMap", code=2, pred="even"), op("compactMap", k=6, pred="lt"), op("lastWhere", k=0, pred="lt"), op("reduce", k=9223372036854775807), request(3), request(0)]),
    ("s114", False, [event("demand", each=1, initial=4), op("prefixWhile", k=-2, pred="lt"), op("contains", k=1), op("filter", k=5, pred="lt"), op("max"), op("prefix", count=0), send(12), request(0), send(10), send(12)]),
    ("s134", True, [request(3), send(1), request(0), send(14), send(3), send(-2), request()]),
    ("s149", False, [op("prefixWhile", pred="even"), op("prefix", count=3), op("first"), op("collect", count=0), op("prepend", values=[]), send(-5), send(12), FINISH]),
    ("s154", True, [event("demand", each=1, initial=0), op("filter", pred="even"), op("append", values=[-1]), send(7), request(0), request(1)]),
    ("s159", True, [event("demand", each=0, initial=0), op("allSatisfy", k=6, pred="lt"), op("append", values=[-1]), op("compactMap", pred="even"), send(-1), send(18), request(0), request(1), FINISH]),
    ("s264", False, [op("filter", pred="even"), op("combineLatest", side=1), op("collect", count=0), event("finish", to=1)]),
    ("s359", True, [event("demand", each=0, initial=4), op("collect", count=0), send(-4), send(16), send(0), send(-4), FINISH]),
    ("s454", True, [event("demand", each=1), op("flatMap", count=0, values=[6, -3, 6]), op("removeDuplicates"), send(15), send(9), FINISH]),
    ("s519", False, [event("source", kind="current", value=9), op("filter", k=-2, pred="lt"), op("collect", count=0), send(-3), SUBSCRIBE, FINISH]),
    ("s539", True, [op("compactMap", k=4, pred="lt"), op("compactMap", k=5, pred="lt"), op("combineLatest", side=1), op("first"), request(2), send(8), request(0), send(-4), event("finish", to=1), send(15), FINISH, FINISH, request(1), request(1)]),
    ("s544", True, [event("source", kind="current", value=1), event("demand", each=2, initial=2), op("compactMap", k=-1, pred="lt"), op("collect", count=0), op("scan", k=-2), send(-5), request(1), send(18), request(2), CANCEL, send(-3), send(8), send(13), CANCEL]),
    ("s549", False, [op("scan", k=-1), op("tryMap", code=2, k=-1, pred="lt"), op("buffer", count=3, prefetch="keepFull", whenFull="dropNewest"), op("prepend", values=[]), send(2), send(7), request(0)]),
    ("s569", True, [event("demand", each=1), op("filter", pred="even"), op("compactMap", k=4, pred="lt"), op("tryMap", code=1, pred="even"), op("prefix", count=3), request(2), request(0), send(2), request(), FINISH]),
    ("s589", True, [op("dropWhile", pred="even"), op("max"), op("min"), op("prefix", count=1), op("scale", k=9007199254740992), send(14), request(2), send(-2), send(6), send(-1), send(17), send(-2), send(-5), request(0), send(5), request()]),
    ("s744", True, [event("demand", each=1, initial=1), op("reduce", k=2), op("collect", count=0), send(-3), send(-3), send(-1), send(-3), request(1), send(11), send(15), send(16), send(4), send(16), event("fail", code=2)]),
    ("s789", False, [event("demand", each=2), op("merge", side=1), op("collect", count=0), SUBSCRIBE, send(16), event("finish", to=1), send(11), send(16), send(8), request(1), send(2, to=1), send(20), send(2), event("fail", code=3)]),
    ("s799", True, [event("demand", each=1, initial=0), op("combineLatest", side=1), op("map", k=2), op("filter", k=6, pred="lt"), op("scale", k=5), request(2), send(15), request(), send(0, to=1), FINISH, request(0)]),
    ("s859", False, [event("demand", each=0, initial=0), op("collect", count=0), send(5), send(5), send(16), send(8), FINISH]),
    ("s874", False, [event("demand", each=1, initial=0), event("source", kind="current", value=-3), op("catch", k=4), op("contains", k=0), op("collect", count=0), send(-2), send(-1), send(8), send(1), send(0), send(12), send(15), request(), request(1), FINISH]),
    ("s919", True, [op("reduce", k=3), send(15), send(3), send(19), send(17), send(-4611686018427387904), request(1), send(2), request(0), request(3), send(0), event("fail", code=1)]),
    ("s924", True, [event("source", kind="current", value=9), event("demand", each=2, initial=3), op("map", k=1), op("count"), op("lastWhere", k=4, pred="lt"), send(-1), request(0), event("fail", code=1)]),
    ("s949", True, [event("source", kind="current", value=4), op("dropWhile", pred="even"), request(1), request(3), send(8), request(0), send(12), send(1), send(13), request(1), request(), send(10), FINISH]),
    ("s954", False, [op("count"), op("collect", count=0), send(5), send(-9223372036854775808), send(5), send(-3), send(17), FINISH]),
    ("s959", False, [event("demand", each=0, initial=1), op("tryMap", code=1, k=4, pred="lt"), op("prefix", count=0), send(13), send(1), send(2), send(8), event("fail", code=1), request(0)]),
]

# One operator over a subject, by what a request of zero did in four cases, "X" where it ended the
# simulator's host and "." where the case ran to its end: [operator, send, request 0, send];
# [operator, send, cancel, request 0]; [operator, send, finish, request 0]; and the first again
# with a buffer before the operator.
ZERO_BY_OPERATOR = {
    "map": "XXX.", "scale": "XXX.", "filter": "XXX.", "compactMap": "XXX.", "scan": "XXX.",
    "tryMap": "X...", "prefix": "X...", "outputAt": "X...", "retry": "X...", "append": "X...", "prepend": "X...",
    "bufferKeep": "...-", "bufferReq": "...-", "merge": "....",
    "removeDuplicates": "XXXX", "dropFirst": "XXXX", "dropWhile": "XXXX", "prefixWhile": "XXXX", "first": "XXXX",
    "firstWhere": "XXXX", "last": "XXXX", "lastWhere": "XXXX", "count": "XXXX", "min": "XXXX", "max": "XXXX", "reduce": "XXXX",
    "replaceEmpty": "XXXX", "replaceError": "XXXX", "catch": "XXXX", "collect": "XXXX", "collectAll": "XXXX", "flatMap": "XXXX",
    "allSatisfy": "XXXX", "contains": "XXXX", "zip": "XXXX", "combineLatest": "XXXX",
}
OBSERVED_OPERATORS = {
    "map": op("map", k=1), "scale": op("scale", k=2), "filter": op("filter", pred="even"), "compactMap": op("compactMap", pred="even"),
    "tryMap": op("tryMap", pred="lt", k=0, code=2), "removeDuplicates": op("removeDuplicates"), "dropFirst": op("dropFirst", count=1),
    "dropWhile": op("dropWhile", pred="even"), "prefix": op("prefix", count=3), "prefixWhile": op("prefixWhile", pred="even"),
    "first": op("first"), "firstWhere": op("firstWhere", pred="even"), "last": op("last"), "lastWhere": op("lastWhere", pred="even"),
    "outputAt": op("outputAt", count=1), "count": op("count"), "min": op("min"), "max": op("max"), "reduce": op("reduce", k=1),
    "scan": op("scan", k=1), "replaceEmpty": op("replaceEmpty", k=1), "replaceError": op("replaceError", k=1), "catch": op("catch", k=1),
    "append": op("append", values=[1]), "prepend": op("prepend", values=[1]), "collect": op("collect", count=2), "collectAll": op("collect"),
    "flatMap": op("flatMap", values=[1]), "bufferKeep": op("buffer", count=2, prefetch="keepFull", whenFull="dropNewest"),
    "bufferReq": op("buffer", count=2, prefetch="byRequest", whenFull="dropOldest"), "retry": op("retry", count=1),
    "allSatisfy": op("allSatisfy", pred="even"), "contains": op("contains", k=1), "merge": op("merge", side=1), "zip": op("zip", side=1),
    "combineLatest": op("combineLatest", side=1),
}
_PLAIN = ("map", "scale", "filter", "compactMap", "tryMap", "removeDuplicates", "dropFirst", "dropWhile", "prefix", "prefixWhile", "scan")
_CHAIN = [OBSERVED_OPERATORS[name] for name in _PLAIN]
_CURRENT, _DEMAND = event("source", kind="current", value=5), event("demand", initial=2, each=1)
_KEEP, _BY_REQUEST = OBSERVED_OPERATORS["bufferKeep"], OBSERVED_OPERATORS["bufferReq"]
_COLLECT, _FLAT_MAP = op("collect", count=0), op("flatMap", count=0, values=[1])
# Further cases of that run, as TRIAL.
OBSERVED = [
    ("rz_cancel", True, [send(2), CANCEL, request(0)]),
    ("rz_cancel_current", True, [_CURRENT, CANCEL, request(0)]),
    ("rz_cancel_chain", True, _CHAIN + [send(2), CANCEL, request(0)]),
    ("rz_finish", True, [send(2), FINISH, request(0)]),
    ("rz_finish_current", True, [_CURRENT, FINISH, request(0)]),
    ("rz_finish_chain", True, _CHAIN + [send(2), FINISH, request(0)]),
    ("rz_fail", True, [event("fail", code=3), request(0)]),
    ("rz_fail_chain", True, _CHAIN + [send(2), event("fail", code=3), request(0)]),
    ("rz_late_finish", False, [FINISH, SUBSCRIBE, request(0)]),
    ("rz_no_sub", False, [request(0), SUBSCRIBE, send(1)]),
    ("rz_prefix0_before", True, [op("prefix", count=0), request(0), send(1)]),
    ("rz_prefix0_after", False, [op("prefix", count=0), send(1), request(0)]),
    ("rz_prepend_buffer", False, [_KEEP, op("prepend", values=[]), send(2), request(0)]),
    ("c0_bufkeep_finite", False, [_DEMAND, _KEEP, _COLLECT, send(1), send(2), send(3), request(1), FINISH]),
    ("c0_bufreq_finite", False, [_DEMAND, _BY_REQUEST, _COLLECT, send(1), send(2), send(3), request(1), FINISH]),
    ("c0_unl_then_req", True, [_COLLECT, send(1), request(2), send(2), FINISH]),
    ("c0_init0_unl", False, [event("demand", initial=0), _COLLECT, send(1), request(), send(2), FINISH]),
    ("c0_init0_only", False, [event("demand", initial=0), _COLLECT, send(1), FINISH]),
    ("c0_then_map_unl", False, [_COLLECT, op("map", k=1), send(1), FINISH]),
    ("c0_cancel_req", False, [event("demand", initial=0, each=1), _COLLECT, send(1), CANCEL, request(1)]),
    ("c0_finish_req", False, [_COLLECT, send(1), FINISH, request(1)]),
    ("f0_plain", True, [_FLAT_MAP, send(1)]),
    ("f0_late", True, [_FLAT_MAP, send(1), SUBSCRIBE, send(2)]),
    ("f0_bufkeep", False, [_KEEP, _FLAT_MAP, send(1), send(2), FINISH]),
    ("f0_bufreq", False, [_BY_REQUEST, _FLAT_MAP, send(1), send(2), FINISH]),
    ("f0_bufkeep_ops", False, [_DEMAND, _KEEP, _FLAT_MAP, op("map", k=1), send(1), send(2), request(1), FINISH]),
]
# Two cases of the seeds 0 to 5999 as the generator made them with the rules X6 to X8 (README.md,
# "An element without demand"), and what bounds them.
OBSERVED += [
    ("e_s1084", True, [event("demand", each=0, initial=0), event("source", kind="current", value=5), op("replaceEmpty", k=4),
                       op("replaceError", k=1), request(1), request(2), send(6), event("fail", code=1)]),
    ("e_s4234", True, [event("demand", each=0, initial=1), op("replaceEmpty", k=3), op("catch", k=5), op("append", values=[]),
                       send(1), send(-1), send(6), send(-4), send(-4), send(8), send(4), send(-5), send(13)]),
]
for _prefetch, _whenFull, _ended in (("byRequest", "dropNewest", False), ("byRequest", "dropOldest", True),
                                     ("keepFull", "dropNewest", True), ("keepFull", "dropOldest", True)):
    _one = op("buffer", count=0, prefetch=_prefetch, whenFull=_whenFull)
    OBSERVED += [
        ("b0_%s_%s" % (_prefetch, _whenFull), _ended, [_one, send(1), send(2), FINISH]),
        ("b0d_%s_%s" % (_prefetch, _whenFull), _ended, [event("demand", initial=0), _one, send(1), send(2), request(1), FINISH]),
    ]
for _name, _flags in ZERO_BY_OPERATOR.items():
    _one = OBSERVED_OPERATORS[_name]
    _forms = (("live", [_one, send(2), request(0), send(4)]), ("cancel", [_one, send(2), CANCEL, request(0)]),
              ("finish", [_one, send(2), FINISH, request(0)]), ("overbuf", [_KEEP, _one, send(2), request(0), send(4)]))
    OBSERVED += [("%s_%s" % (form, _name), flag == "X", ops) for (form, ops), flag in zip(_forms, _flags) if flag != "-"]
# The cases above that ran to their end and that the rules keep out all the same: the generator
# cannot tell from a case that the subscriber has got its completion, nor what an operator after
# a collect with a count of zero asks it for.
KEPT_OUT = {
    "s114", "s959", "s149", "s874", "rz_late_finish", "rz_prefix0_after", "c0_finish_req",
    "finish_tryMap", "finish_prefix", "finish_outputAt", "finish_retry", "finish_append", "finish_prepend",
}

TASKS = [
    {"seeds": (0, SEEDS)},
    {"seeds": (0, SEEDS)},
    {"seeds": (SEEDS - 7, 14)},
    {"batch": {"fuzz": 1, "module": "Combine", "cases": [{"id": name, "ops": ops} for name, ops, _ in FIXED]}},
] + [{"batch": {"fuzz": 1, "module": "Combine", "cases": [{"id": "unknown_" + what, "ops": ops}]}, "refused": True} for what, ops in REFUSED]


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
    if sum(is_upstream_end(item) for item in ops) > 1:
        found.append("a second end of the upstream")
    if sum(item["op"] == "cancel" for item in ops) > 1:
        found.append("a second cancel")
    return found


def is_upstream_end(item):
    return item["op"] in ("finish", "fail") and "to" not in item


PASSING = ("map", "scale", "filter", "compactMap", "scan")
PASSING_UNTIL_CANCELLED = ("tryMap", "prefix", "outputAt", "retry", "append", "prepend")
TAKING = ("buffer", "merge")


def zero_ends(names, cancelled):
    """Whether a request of zero made of the subscription of these operators over a subject ends
    the simulator's host (README.md, "A demand of zero")."""
    for name in reversed(names):
        if name in TAKING or (cancelled and name in PASSING_UNTIL_CANCELLED):
            return False
        if name not in PASSING + PASSING_UNTIL_CANCELLED:
            return True
    return True


def excluded(case):
    """What a case holds that the exclusion rules at the head of Generator.swift keep out of every case."""
    found = []
    ops = case["ops"]
    chain = [item for item in ops if item["op"] == "operator"]
    names = [item["name"] for item in chain]
    attached = not any(item["op"] == "subscribe" for item in ops)
    cancelled = counted = False
    for item in ops:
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
        if item["op"] == "subscribe":
            attached = True
        if item["op"] == "cancel":
            cancelled = cancelled or attached
        if item["op"] == "request" and item.get("count") == 0 and attached and zero_ends(names, cancelled):
            found.append("X6: a request of zero that reaches a subscription which does not take one")
        if item["op"] == "request" and item.get("count", 0) > 0 and attached and not cancelled:
            counted = True
        if item["op"] == "demand" and item.get("initial", 0) > 0:
            counted = True
    for index, item in enumerate(chain):
        if item.get("count") != 0 or not zero_ends(names[:index], False):
            continue
        if item["name"] == "collect" and (counted or any(name not in PASSING for name in names[index + 1:])):
            found.append("X7: a collect with a count of zero that is asked for a number of arrays")
        if item["name"] == "flatMap":
            found.append("X8: a flatMap with a count of zero over operators that take no request of zero")
        if item["name"] == "buffer" and item.get("prefetch") == "keepFull":
            found.append("X10: a buffer with a count of zero that keeps itself full over operators that take no request of zero")
    if "replaceEmpty" in names and any(item["op"] == "demand" for item in ops) \
            and any(name in ("replaceError", "catch") for name in names[names.index("replaceEmpty"):]):
        found.append("X11: a replaceEmpty before replaceError or catch under a limited demand")
    if any(item["name"] == "buffer" and item.get("count") == 0 and item.get("whenFull") == "dropOldest" for item in chain):
        found.append("X9: a buffer with a count of zero that drops the oldest element")
    return found


def after(ops, first, then=lambda item: True):
    """Whether an event `then` holds for stands after one `first` holds for."""
    seen = False
    for item in ops:
        if seen and item["op"] in EVENTS and then(item):
            return True
        seen = seen or first(item)
    return False


def is_cancel(item):
    return item["op"] == "cancel"


# What some case of the seeds must hold, valid or boundary, so that the generator makes it at all.
COVERED = {
    "two subscribe events": lambda ops: sum(item["op"] == "subscribe" for item in ops) > 1,
    "an event before a subscribe": lambda ops: after(ops, lambda item: item["op"] in EVENTS, lambda item: item["op"] == "subscribe"),
    "a request of zero": lambda ops: any(item["op"] == "request" and item.get("count") == 0 for item in ops),
    "a collect with a count of zero": lambda ops: any(item.get("name") == "collect" and item.get("count") == 0 for item in ops),
    "a flatMap with a count of zero": lambda ops: any(item.get("name") == "flatMap" and item.get("count") == 0 for item in ops),
    "a buffer with a count of zero": lambda ops: any(item.get("name") == "buffer" and item.get("count") == 0 for item in ops),
    "a second end of the upstream": lambda ops: after(ops, is_upstream_end, is_upstream_end),
    "a second cancel": lambda ops: after(ops, is_cancel, is_cancel),
}
# What some valid case must hold, and the least share of the valid cases that must, in percent.
COVERED_VALID = {
    "an event after a cancel": (5, lambda ops: after(ops, is_cancel)),
    "a send after a cancel": (3, lambda ops: after(ops, is_cancel, lambda item: item["op"] == "send")),
    "a request after a cancel": (1, lambda ops: after(ops, is_cancel, lambda item: item["op"] == "request")),
    "an end of the upstream after a cancel": (1, lambda ops: after(ops, is_cancel, is_upstream_end)),
    "an event after the end of the upstream": (15, lambda ops: after(ops, is_upstream_end)),
    "a send after the end of the upstream": (10, lambda ops: after(ops, is_upstream_end, lambda item: item["op"] == "send")),
    "a request after the end of the upstream": (3, lambda ops: after(ops, is_upstream_end, lambda item: item["op"] == "request")),
    "a cancel after the end of the upstream": (1, lambda ops: after(ops, is_upstream_end, is_cancel)),
    "an event after a failure of the upstream": (3, lambda ops: after(ops, lambda item: item["op"] == "fail" and "to" not in item)),
    "a cancel that is the last event": (3, lambda ops: is_cancel(ops[-1])),
    "an end of the upstream that is the last event": (15, lambda ops: is_upstream_end(ops[-1])),
    "neither a cancel nor an end of the upstream": (10, lambda ops: not any(is_cancel(item) or is_upstream_end(item) for item in ops)),
}


def rules_against_the_record():
    """What `excluded` says of the cases the simulator has run that differs from what they did."""
    problems = []
    for name, ended, ops in TRIAL + OBSERVED:
        rules = [rule for rule in excluded({"ops": ops}) if rule.split(":")[0] in ("X4", "X6", "X7", "X8", "X9", "X10", "X11")]
        if ended and not rules:
            problems.append("no exclusion rule keeps out %s, which ended the simulator's host" % name)
        if not ended and bool(rules) != (name in KEPT_OUT):
            problems.append("%s ran to its end in the simulator and %s" % (name, "; ".join(rules) or "is in KEPT_OUT, but no rule keeps it out"))
    return problems


def verify(answers):
    problems = []
    (first, outcomes), (second, _), (third, _), (fixed, logs) = answers[:4]
    refusals = answers[4:]
    problems += rules_against_the_record()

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
    generated = [case["ops"] for case in first["cases"] if isinstance(case.get("ops"), list)]
    valid = [case["ops"] for case in first["cases"] if case.get("class") == "valid" and case.get("ops")]
    for what, holds in COVERED.items():
        if not any(holds(ops) for ops in generated):
            problems.append("no case of %d seeds holds %s" % (SEEDS, what))
    for what, (least, holds) in COVERED_VALID.items():
        share = sum(bool(holds(ops)) for ops in valid) * 100 / max(len(valid), 1)
        if share < least:
            problems.append("%.1f%% of the valid cases hold %s, not %d%% or more" % (share, what, least))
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
    for (what, _), (_, answer) in zip(REFUSED, refusals):
        if not isinstance(answer, dict) or "refused its input" not in answer.get("refused", ""):
            problems.append("the interpreter did not refuse a batch with an unknown %s: %r" % (what, answer))
    return problems[:50]
