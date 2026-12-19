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
HUGE_VALUES = (INT_MAX, INT_MIN, 2 ** 62, -(2 ** 62), 2 ** 53, INT_MAX - 1)
SEEDS = 1000
EXTRA_RANGES = (1000, 2000, 3000, 4000, 5000, 6000, 7000)
SINGLE_OPERATORS = (
    "map", "scale", "filter", "compactMap", "tryMap", "removeDuplicates", "dropFirst", "dropWhile", "prefix", "prefixWhile",
    "first", "firstWhere", "last", "lastWhere", "outputAt", "count", "min", "max", "reduce", "scan", "replaceEmpty",
    "replaceError", "catch", "append", "prepend", "collect", "flatMap", "buffer", "retry", "allSatisfy", "contains", "merge",
    "zip", "combineLatest",
)
TIMED = ("delay", "debounce", "throttle", "timeout", "receiveOn", "subscribeOn", "measureInterval", "collectByTime", "collectByTimeOrCount")
OPERATORS = SINGLE_OPERATORS + TIMED + (
    "share", "multicast", "makeConnectable", "autoconnect", "switchToLatest",
    "appendPublisher", "prependPublisher", "dropUntilOutput", "prefixUntilOutput",
    "stringMap", "mapError", "setFailureType", "tryCatch", "replaceNil", "ignoreOutput", "removeDuplicatesBy",
    "tryRemoveDuplicates", "tryFilter", "tryCompactMap", "tryDropWhile", "tryPrefixWhile", "tryFirstWhere",
    "tryLastWhere", "tryAllSatisfy", "tryContains", "tryMin", "tryMax", "tryReduce", "tryScan", "outputIn",
    "encode", "decode", "handleEvents", "print",
)
EVENTS = ("subscribe", "send", "finish", "fail", "request", "cancel", "connect", "disconnect", "advance")
SETUP = ("source", "demand", "subscriber")
SOURCES = ("passthrough", "current", "published", "assignPublished", "future", "deferred", "just", "empty", "fail", "record", "sequence", "text")
SUBSCRIBERS = ("recording", "sink", "assign")
# The most a count may be in a valid case, and the least, by operator.
VALID_COUNTS = {"prefix": (1, 3), "dropFirst": (1, 3), "outputAt": (0, 3), "collect": (1, 3), "collectByTimeOrCount": (1, 3), "flatMap": (1, 2), "buffer": (1, 3), "retry": (0, 2), "outputIn": (0, 3)}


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

# Source traces use the public observations in Published.md, Future.md, Sink.md and Sequence.md.
FIXED += [
    ("published", [event("source", kind="published", value=1), send(2), CANCEL, send(3)],
     ["subscription", "value 1", "> send", "willChange 1", "value 2", "property 2", "> cancel", "> send", "willChange 2", "property 3"]),
    ("assign_published", [event("source", kind="assignPublished", value=1), send(2)],
     ["subscription", "value 1", "> send", "willChange 1", "value 2", "property 2"]),
    ("future_pending", [event("source", kind="future"), send(3), send(4)],
     ["subscription", "> send", "value 3", "finished", "> send"]),
    ("future_failure", [event("source", kind="future"), event("fail", code=4)],
     ["subscription", "> fail", "failure 4"]),
    ("future_resolved", [event("source", kind="future", value=3), SUBSCRIBE],
     ["> subscribe", "subscription", "value 3", "finished"]),
    ("deferred", [event("source", kind="deferred", values=[2, 3]), SUBSCRIBE],
     ["> subscribe", "factory", "subscription", "value 2", "value 3", "finished", "factory calls 1"]),
    ("deferred_not_attached_until_event", [event("source", kind="deferred", values=[2]), send(4), SUBSCRIBE],
     ["> send", "> subscribe", "factory", "subscription", "value 2", "finished", "factory calls 1"]),
    ("just", [event("source", kind="just", value=4), event("demand", initial=0), request(1)],
     ["subscription", "> request", "value 4", "finished"]),
    ("empty", [event("source", kind="empty")], ["subscription", "finished"]),
    ("empty_pending", [event("source", kind="empty", completeImmediately=False), request(1)],
     ["subscription", "> request"]),
    ("fail_source", [event("source", kind="fail", code=3)], ["subscription", "failure 3"]),
    ("record_source", [event("source", kind="record", values=[1, 2], code=3)],
     ["subscription", "value 1", "value 2", "failure 3"]),
    ("sequence_source", [event("source", kind="sequence", values=[1, 2]), op("map", k=2)],
     ["subscription", "value 3", "value 4", "finished"]),
    ("sink", [event("subscriber", kind="sink"), send(2), FINISH],
     ["> send", "value 2", "> finish", "finished"]),
    ("sink_cancel", [event("subscriber", kind="sink"), send(2), CANCEL, send(3), FINISH],
     ["> send", "value 2", "> cancel", "> send", "> finish"]),
    ("assign_failure", [event("subscriber", kind="assign"), send(2), event("fail", code=3)],
     ["> send", "assigned 2", "> fail", "assigned 0"]),
    ("assign", [event("subscriber", kind="assign"), send(2), CANCEL, send(3)],
     ["> send", "assigned 2", "> cancel", "> send"]),
]

# Connectable.md, Combining.md, Flattening.md and SequenceOperators.md,
# respectively the public subject, value, and completion observations.
FIXED += [
    ("numbered_share", [op("share"), event("subscriber", subscriber=1, kind="recording"),
                        event("demand", subscriber=1, initial=1), send(1), send(2),
                        event("request", subscriber=1, count=1), send(3),
                        event("cancel", subscriber=1), send(4)],
     ["subscriber 0", "subscription", "> send", "value 1", "> send", "value 2",
      "> request subscriber 1", "> send", "value 3", "> cancel subscriber 1", "> send", "value 4",
      "subscriber 1", "subscription", "> send", "value 1", "> send",
      "> request subscriber 1", "> send", "value 3", "> cancel subscriber 1", "> send"]),
    ("multicast_connect", [op("multicast"), send(1), event("connect"), send(2), event("disconnect"), send(3)],
     ["subscription", "> send", "> connect", "> send", "value 2", "> disconnect", "> send"]),
    ("multicast_repeated_connections", [op("multicast"), event("connect"), event("connect"), send(1),
                                        event("disconnect"), send(2), event("connect"), send(3)],
     ["subscription", "> connect", "> connect", "> send", "value 1", "value 1",
      "> disconnect", "> send", "> connect", "> send", "value 3"]),
    ("multicast_connect_after_finish", [op("multicast"), FINISH, event("connect"), send(1)],
     ["subscription", "> finish", "> connect", "finished", "> send"]),
    ("make_connectable_before_subscribe", [op("makeConnectable"), event("connect"), send(1), SUBSCRIBE, send(2)],
     ["> connect", "> send", "> subscribe", "subscription", "> send", "value 2"]),
    ("make_connectable", [op("makeConnectable"), send(1), event("connect"), send(2)],
     ["subscription", "> send", "> connect", "> send", "value 2"]),
    ("autoconnect", [op("autoconnect"), send(1), FINISH],
     ["subscription", "> send", "value 1", "> finish", "finished"]),
    ("switch_latest", [op("switchToLatest", sides=[1, 2]), send(1), send(5, 1), send(2), send(6, 1), send(7, 2)],
     ["subscription", "> send", "> send", "value 5", "> send", "> send", "> send", "value 7"]),
    ("merge_three", [op("merge", sides=[1, 2]), send(1), send(2, 1), send(3, 2)],
     ["subscription", "> send", "value 1", "> send", "value 2", "> send", "value 3"]),
    ("zip_four", [op("zip", sides=[1, 2, 3]), send(1), send(2, 1), send(3, 2), send(4, 3)],
     ["subscription", "> send", "> send", "> send", "> send", "value 10"]),
    ("latest_three", [op("combineLatest", sides=[1, 2]), send(1), send(2, 1), send(3, 2), send(4)],
     ["subscription", "> send", "> send", "> send", "value 6", "> send", "value 9"]),
    ("append_publisher", [op("appendPublisher"), send(1), FINISH, send(2, 1), event("finish", to=1)],
     ["subscription", "> send", "value 1", "> finish", "> send", "value 2", "> finish", "finished"]),
    ("prepend_publisher", [op("prependPublisher"), send(1), send(2, 1), event("finish", to=1), send(3)],
     ["subscription", "> send", "> send", "value 2", "> finish", "> send", "value 3"]),
    ("drop_until", [op("dropUntilOutput"), send(1), send(2, 1), send(3)],
     ["subscription", "> send", "> send", "> send", "value 3"]),
    ("prefix_until", [op("prefixUntilOutput"), send(1), send(2, 1), send(3)],
     ["subscription", "> send", "value 1", "> send", "finished", "> send"]),
]

# Variant traces: Mapping.md, Filtering.md, Reducing.md, SequenceOperators.md,
# ErrorHandling.md, Buffering.md and Debugging.md, "Answers of the oracle run".
FIXED += [
    ("typed_source", [event("source", kind="text"), event("send", text="abc"), event("send", text=""), event("fail", code=3)],
     ["subscription", "> send", "value 3", "> send", "value 0", "> fail", "failure 3"]),
    ("encode_throw", [op("encode", throwOn=2, code=7), send(2), FINISH],
     ["subscription", "> send", "failure 7", "> finish"]),
    ("string_map", [op("stringMap"), send(-12), FINISH],
     ["subscription", "> send", "value 3", "> finish", "finished"]),
    ("map_error", [op("mapError", k=2), event("fail", code=3)],
     ["subscription", "> fail", "failure 5"]),
    ("set_failure_type", [op("setFailureType", k=4), event("fail", code=3)],
     ["subscription", "> fail", "value 4", "finished"]),
    ("try_catch_recover", [op("tryCatch", k=2), event("fail", code=3)],
     ["subscription", "> fail", "value 5", "finished"]),
    ("try_catch_throw", [op("tryCatch", throwOn=3, code=7), event("fail", code=3)],
     ["subscription", "> fail", "failure 7"]),
    ("replace_nil", [op("replaceNil", pred="even", k=9), send(2), send(3), FINISH],
     ["subscription", "> send", "value 9", "> send", "value 3", "> finish", "finished"]),
    ("ignore_output", [op("ignoreOutput"), send(2), FINISH],
     ["subscription", "> send", "> finish", "finished"]),
    ("duplicates_by", [op("removeDuplicatesBy", pred="even"), send(2), send(4), send(3)],
     ["subscription", "> send", "value 2", "> send", "> send", "value 3"]),
    ("output_in", [op("outputIn", lower=1, count=3), send(2), send(4), send(6), send(8)],
     ["subscription", "> send", "> send", "value 4", "> send", "value 6", "finished", "> send"]),
    ("encode", [op("encode"), send(-12), FINISH],
     ["subscription", "> send", "value 5", "> finish", "finished"]),
    ("decode", [op("decode", pred="even"), send(3), send(2), FINISH],
     ["subscription", "> send", "value 3", "> send", "failure -1", "> finish"]),
    ("handle_events", [op("handleEvents"), send(2), FINISH],
     ["handle subscription", "subscription", "handle request unlimited", "> send", "handle value 2", "value 2",
      "> finish", "handle finished", "finished"]),
    ("print", [op("print"), send(2), FINISH],
     ["print P: receive subscription: (PassthroughSubject)", "subscription", "print P: request unlimited",
      "> send", "print P: receive value: (2)", "value 2", "> finish", "print P: receive finished", "finished"]),
]
for name in ("tryFilter", "tryCompactMap", "tryDropWhile", "tryPrefixWhile", "tryFirstWhere", "tryLastWhere",
             "tryAllSatisfy", "tryContains", "tryReduce", "tryScan"):
    FIXED.append((name + "_throw", [op(name, pred="even", throwOn=2, code=7), send(2), FINISH],
                  ["subscription", "> send", "failure 7", "> finish"]))
FIXED += [
    ("try_duplicates_throw", [op("tryRemoveDuplicates", pred="even", throwOn=4, code=7), send(2), send(4), FINISH],
     ["subscription", "> send", "value 2", "> send", "failure 7", "> finish"]),
]
for name, value in (("tryMin", 2), ("tryMax", 4)):
    FIXED.append((name + "_success", [op(name), send(2), send(4), FINISH],
                  ["subscription", "> send", "> send", "> finish", "value %d" % value, "finished"]))
    FIXED.append((name + "_throw", [op(name, throwOn=4, code=7), send(2), send(4), FINISH],
                  ["subscription", "> send", "> send", "failure 7", "> finish"]))


# Batches the interpreter must refuse: (what is unknown in it, operations).
def advance(ticks):
    return event("advance", ticks=ticks)


# Timing.md D/H/T/M answers and Schedulers.md R/U answers establish these
# delivery boundaries. Advancing zero also drains work scheduled for now.
FIXED += [
    # CollectByTime.md G3, C1-C3, C7, E1/E4 and X1.
    ("collect_by_time_clock", [op("collectByTime", ticks=3), send(2), advance(2), send(4), advance(1),
                                advance(3), send(7), FINISH, advance(0)],
     ["subscription", "> send", "> advance", "> send", "> advance", "value 6", "> advance", "> send",
      "> finish", "> advance", "value 7", "finished"]),
    ("collect_by_time_or_count_clock", [op("collectByTimeOrCount", ticks=3, count=2), send(2), send(4),
                                        advance(0), send(7), advance(3), send(9), event("fail", code=4), advance(0)],
     ["subscription", "> send", "> send", "> advance", "value 6", "> send", "> advance", "value 7",
      "> send", "> fail", "> advance", "failure 4"]),
    ("collect_by_time_or_count_zero", [op("collectByTimeOrCount", ticks=3, count=0), send(7), advance(0)],
     ["subscription", "> send", "> advance", "value 7"]),
    ("collect_by_time_cancel", [op("collectByTime", ticks=3), send(7), CANCEL, advance(3)],
     ["subscription", "> send", "> cancel", "> advance"]),
    ("delay_clock", [op("delay", ticks=3), send(7), advance(2), advance(1), FINISH, advance(3)],
     ["subscription", "> send", "> advance", "> advance", "value 7", "> finish", "> advance", "finished"]),
    ("debounce_clock", [op("debounce", ticks=3), send(7), advance(2), send(8), advance(1), advance(2)],
     ["subscription", "> send", "> advance", "> send", "> advance", "> advance", "value 8"]),
    ("throttle_latest_clock", [op("throttle", ticks=3, latest=True), send(7), send(8), advance(0)],
     ["subscription", "> send", "> send", "> advance", "value 8"]),
    ("throttle_first_clock", [op("throttle", ticks=3, latest=False), send(7), send(8), advance(0)],
     ["subscription", "> send", "> send", "> advance", "value 7"]),
    ("timeout_clock", [op("timeout", ticks=3, code=7), advance(2), send(1), advance(0), advance(2), advance(1)],
     ["subscription", "> advance", "> send", "> advance", "value 1", "> advance", "> advance", "failure 7"]),
    ("timeout_finished_clock", [op("timeout", ticks=3), advance(2), advance(1), advance(6), send(7)],
     ["subscription", "> advance", "> advance", "finished", "> advance", "> send"]),
    ("timeout_cancel_clock", [op("timeout", ticks=3, code=7), advance(2), CANCEL, advance(6)],
     ["subscription", "> advance", "> cancel", "> advance"]),
    ("receive_on_clock", [op("receiveOn"), send(7), FINISH, advance(0)],
     ["subscription", "> send", "> finish", "> advance", "value 7", "finished"]),
    ("subscribe_on_clock", [op("subscribeOn"), send(7), advance(0), send(8), CANCEL, advance(0), send(9)],
     ["> send", "> advance", "subscription", "> send", "value 8", "> cancel", "> advance", "> send"]),
    ("measure_interval_clock", [op("measureInterval"), advance(3), send(7), advance(2), send(8), FINISH],
     ["subscription", "> advance", "> send", "value 3", "> advance", "> send", "value 2", "> finish", "finished"]),
    ("delay_equal_deadlines", [op("delay", ticks=2), send(7), send(8), FINISH, advance(2)],
     ["subscription", "> send", "> send", "> finish", "> advance", "value 7", "value 8", "finished"]),
    ("delay_measure_deadlines", [op("delay", ticks=5), op("measureInterval"), send(7), advance(3), send(8), advance(10)],
     ["subscription", "> send", "> advance", "> send", "> advance", "value 5", "value 3"]),
    ("delay_cancel_pending", [op("delay", ticks=2), send(7), CANCEL, advance(2)],
     ["subscription", "> send", "> cancel", "> advance"]),
    ("delay_no_implicit_advance", [op("delay", ticks=2), send(7)],
     ["subscription", "> send"]),
    ("subscribe_receive_clock", [op("subscribeOn"), op("receiveOn"), advance(0), send(8), advance(0)],
     ["> advance", "subscription", "> send", "> advance", "value 8"]),
    ("measure_same_time", [op("measureInterval"), send(7)],
     ["subscription", "> send", "value 0"]),
]


REFUSED = [
    ("negative_advance", [advance(-1)]),
    ("excessive_advance", [advance(1001)]),
    ("nonpositive_interval", [op("timeout", ticks=0)]),
    ("excessive_interval", [op("delay", ticks=1001)]),
    ("zero_collect_interval", [op("collectByTime", ticks=0)]),
    ("excessive_collect_interval", [op("collectByTimeOrCount", ticks=1001, count=2)]),
    ("operator", [op("noSuchOperator")]),
    ("operation", [{"op": "noSuchOperation"}]),
    ("prefetch", [op("buffer", count=2, prefetch="noSuchPrefetch", whenFull="dropNewest")]),
    ("whenFull", [op("buffer", count=2, prefetch="keepFull", whenFull="noSuchWhenFull")]),
    ("predicate", [op("filter", pred="noSuchPredicate")]),
    ("source", [event("source", kind="noSuchSource")]),
    ("subscriber", [event("subscriber", kind="noSuchSubscriber")]),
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
# Cases of the fuzz runs of the seeds 0 to 39999 (README.md, "A failure before the subscription"),
# "r_s<seed>" being what the generator with the rules up to X11 made of the seed: the four that
# ended the simulator's host, the one whose three runs did not record the same (r_s25786, marked
# as they are: no record of it can be compared), and the cases around them that ran to their end
# and recorded the same on both sides.
FUZZ_RUNS = [
    ("r_s949", False, [event("source", kind="current", value=4), op("tryMap", code=1, pred="even"), op("buffer", count=2, prefetch="keepFull",
                       whenFull="dropOldest"), op("flatMap", count=0, values=[8, 1, -3]), op("contains", k=4), send(1), event("fail", code=9),
                       send(13), event("fail", code=9)]),
    ("r_s3280", False, [event("demand", each=2, initial=3), op("min"), op("removeDuplicates"), op("replaceEmpty", k=1), op("retry", count=1),
                        request(2), send(11), send(8), send(1), send(11), event("fail", code=1), CANCEL]),
    ("r_s3633", False, [event("demand", each=1, initial=2), op("replaceEmpty", k=-2), op("flatMap", count=2, values=[0, 9, 9]), request(1),
                        request(2), send(0), send(8), request(), send(11), send(20), request(1), send(8)]),
    ("r_s4604", False, [event("source", kind="current", value=9), event("demand", each=1, initial=1), op("replaceError", k=0), op("replaceEmpty",
                        k=0), op("retry", count=1), op("buffer", count=2, prefetch="keepFull", whenFull="dropNewest"), op("flatMap", count=0,
                        values=[2]), send(10), CANCEL, send(2), FINISH]),
    ("r_s6481", False, [event("source", kind="current", value=2), event("demand", each=1, initial=3), op("scan", k=-2), op("replaceEmpty", k=5),
                        op("prefixWhile", pred="even"), op("retry", count=1), send(15), send(16)]),
    ("r_s8200", False, [event("source", kind="current", value=-3), op("tryMap", code=3, k=-1, pred="lt"), op("prefix", count=2), op("buffer",
                        count=2, prefetch="byRequest", whenFull="dropNewest"), send(-4), send(15), request(2), send(-1), send(16), send(0),
                        request(2), event("fail", code=3)]),
    ("r_s8420", False, [event("demand", each=2, initial=3), op("replaceEmpty", k=2), op("retry", count=2), op("replaceEmpty", k=-3), request(3),
                        send(7), request(2), send(5), send(-3), send(10), FINISH]),
    ("r_s10245", False, [event("demand", each=1, initial=3), op("replaceEmpty", k=1), op("scale", k=3), op("retry", count=2), FINISH, send(12),
                         send(9), send(11), send(-2), send(19), send(14)]),
    ("r_s11605", False, [event("demand", each=1, initial=3), op("first"), op("replaceEmpty", k=4), op("retry", count=1), send(0), send(8), send(11),
                         send(7), send(16), send(7), send(12)]),
    ("r_s11714", False, [event("demand", each=1, initial=0), op("replaceEmpty", k=2), op("compactMap", k=5, pred="lt"), op("retry", count=2),
                         request(2), send(10), send(-2), send(11), send(18), send(4), send(20), send(8), send(20), FINISH, CANCEL]),
    ("r_s11740", False, [event("source", kind="current", value=1), event("demand", each=2, initial=3), op("contains", k=3), op("merge", side=1),
                         op("replaceEmpty", k=2), op("flatMap", count=2, values=[6, 6]), send(18, 1), request(), send(10), event("finish", to=1),
                         event("fail", code=3), send(9), send(-2)]),
    ("r_s13925", False, [event("demand", each=1, initial=3), op("replaceEmpty", k=-1), op("retry", count=1), op("buffer", count=2,
                         prefetch="byRequest", whenFull="dropNewest"), FINISH, send(-2), send(3), send(-4), send(16)]),
    ("r_s14256", True, [event("source", kind="current", value=6), event("demand", each=0, initial=4), op("tryMap", code=1, pred="even"), op("buffer",
                         count=2, prefetch="byRequest", whenFull="dropOldest"), op("removeDuplicates"), op("filter", k=5, pred="lt"), request(2),
                         send(10), FINISH, send(15), send(6)]),
    ("r_s15234", False, [event("demand", each=0, initial=3), op("count"), op("replaceEmpty", k=5), op("retry", count=2), op("dropFirst",
                         count=9223372036854775807), send(9223372036854775807), FINISH, send(17)]),
    ("r_s15838", False, [event("demand", each=1, initial=4), op("replaceEmpty", k=5), op("flatMap", values=[-1, 9]), op("dropFirst", count=3),
                         op("reduce", k=3), send(13), event("fail", code=1)]),
    ("r_s16126", False, [event("demand", each=2, initial=4), op("replaceEmpty", k=0), op("retry", count=2), op("prepend", values=[2, -3, 8]),
                         send(7), send(-2), FINISH, send(15), send(13), send(19), send(-2), send(20), CANCEL]),
    ("r_s16484", False, [event("source", kind="current", value=5), event("demand", each=1, initial=4), op("replaceEmpty", k=-2), op("retry",
                         count=1), op("outputAt", count=1), op("max"), op("scan", k=9223372036854775807), send(9), send(7), request(2), request(3),
                         send(-4), send(-2), send(18), FINISH]),
    ("r_s17734", False, [event("source", kind="current", value=8), event("demand", each=2, initial=1), op("lastWhere", pred="even"), op("tryMap",
                         code=1, k=4, pred="lt"), op("max"), op("buffer", count=1, prefetch="byRequest", whenFull="dropNewest"), op("flatMap",
                         count=0, values=[2]), send(-4), FINISH, send(-2), send(0), send(16), send(15), send(4611686018427387904), request(2),
                         CANCEL]),
    ("r_s18740", False, [event("demand", each=1, initial=4), op("replaceEmpty", k=3), op("flatMap", values=[8]), op("retry", count=1),
                         op("allSatisfy", k=4, pred="lt"), send(17), send(1), send(16), send(2), send(0), send(-2), request(), send(-1), send(8),
                         CANCEL]),
    ("r_s19909", False, [event("source", kind="current", value=-3), op("tryMap", code=1, k=0, pred="lt"), op("replaceError", k=-2), op("prepend",
                         values=[]), op("buffer", count=2, prefetch="byRequest", whenFull="dropNewest"), op("collect", count=0), FINISH, request(3),
                         send(12), send(13), send(3)]),
    ("r_s20517", False, [event("demand", each=0, initial=4), op("replaceEmpty", k=-2), op("retry", count=2), op("min"), request(2), send(3),
                         send(10), send(17), send(10), request(1), send(5), send(-2), send(-3), send(-5)]),
    ("r_s20836", False, [event("demand", each=1, initial=3), op("replaceEmpty", k=-1), op("retry", count=2), request(2), request(2), request(3),
                         FINISH, request(1), send(1), send(20), request(3)]),
    ("r_s21290", False, [event("demand", each=0, initial=4), op("map", k=-1), op("flatMap", values=[-1, -3]), send(7), send(19), send(14), send(19),
                         send(8), request(1), request(), send(-5), FINISH]),
    ("r_s23236", False, [event("source", kind="current", value=3), op("tryMap", code=3, pred="even"), op("filter", k=2, pred="lt"), op("outputAt",
                         count=3), op("buffer", count=1, prefetch="byRequest", whenFull="dropOldest"), send(5), send(13), send(13), send(14),
                         send(18), send(4), send(-3), FINISH, send(5), send(12), send(17)]),
    ("r_s23495", False, [event("demand", each=1, initial=3), op("replaceEmpty", k=3), op("retry", count=1), send(18), send(13), send(-3), send(12),
                         request(1), send(12)]),
    ("r_s23780", False, [event("source", kind="current", value=-2), event("demand", each=2, initial=2), op("replaceEmpty", k=0), op("collect",
                         count=3), op("prepend", values=[4, 6]), op("retry", count=2), send(14), send(3), send(13), FINISH, send(-2), send(8),
                         send(20), send(11), send(14), send(10), send(18)]),
    ("r_s25540", False, [event("demand", each=0, initial=4), op("replaceEmpty", k=4), op("allSatisfy", k=6, pred="lt"), op("map", k=4), op("retry",
                         count=2), send(-5), send(-2), send(-5), send(3), send(6), send(2), send(4), request(), event("fail", code=1)]),
    ("r_s25786", True, [event("demand", each=0, initial=1), op("replaceEmpty", k=5), op("flatMap", values=[-2, 0, 8]), op("scale", k=1), send(4),
                         send(13), send(-3), request(), event("fail", code=3), send(19), send(-4)]),
    ("r_s27546", False, [event("source", kind="current", value=9), event("demand", each=1, initial=1), op("replaceEmpty", k=-2), op("scan", k=2),
                         op("retry", count=2), send(8), send(5), send(-2), FINISH, send(-1), send(-1)]),
    ("r_s29682", False, [event("demand", each=1, initial=4), op("dropWhile", pred="even"), op("replaceEmpty", k=-1), op("retry", count=0),
                         request(3), send(8), send(0), send(-3)]),
    ("r_s30554", False, [event("demand", each=0, initial=0), op("merge", side=1), op("replaceEmpty", k=2), op("retry", count=2), op("buffer",
                         count=1, prefetch="keepFull", whenFull="dropOldest"), op("buffer", count=0, prefetch="keepFull", whenFull="dropNewest"),
                         CANCEL, event("fail", code=1), event("finish", to=1), send(3), send(16)]),
    ("r_s30826", False, [event("demand", each=0, initial=1), op("flatMap", values=[8, -1, 0]), op("scale", k=1), op("flatMap", count=1, values=[-3]),
                         send(4), send(4), send(20), request(2), request(1), send(-2), send(6), send(20), send(18), send(-4), event("fail", code=3)]),
    ("r_s31880", False, [event("demand", each=1, initial=4), op("replaceEmpty", k=0), op("retry", count=0), op("replaceEmpty", k=-2), op("dropFirst",
                         count=3), send(7), send(5), request(1), send(18), send(20), send(-1), send(-2), send(20)]),
    ("r_s32352", False, [event("demand", each=1), op("replaceEmpty", k=-3), op("retry", count=1), request(3), send(4), send(20), send(6), send(17),
                         send(1), event("fail", code=3)]),
    ("r_s32464", False, [event("demand", each=1, initial=3), op("replaceEmpty", k=3), op("flatMap", count=9223372036854775807, values=[7]),
                         op("retry", count=1), op("append", values=[2, -3]), request(2), send(9), send(12), SUBSCRIBE, send(15), send(1), send(1),
                         send(9), send(8), send(4), FINISH]),
    ("r_s33078", False, [event("demand", each=1, initial=3), op("replaceEmpty", k=-2), op("scale", k=1), op("retry", count=2), op("dropFirst",
                         count=2), request(), send(20), send(9), send(-3), send(19), FINISH, send(2), send(12), send(12), CANCEL]),
    ("r_s33950", True, [event("demand", each=0, initial=3), op("replaceEmpty", k=-2), op("prepend", values=[0, 8, 8]), op("retry", count=1),
                         op("dropWhile", k=0, pred="lt"), send(7), send(3), send(8), request(2), request(), send(6)]),
    ("r_s35302", False, [event("demand", each=1, initial=1), op("count"), op("replaceEmpty", k=-2), op("min"), op("retry", count=2), send(11),
                         event("fail", code=3)]),
    ("r_s35718", False, [event("demand", each=1), op("dropWhile", k=4, pred="lt"), op("replaceEmpty", k=-2), op("retry", count=2), op("map", k=2),
                         send(15), send(-2), send(-1), send(11), FINISH, send(14), send(3), request(3)]),
    ("r_s36602", True, [event("demand", each=0, initial=1), op("replaceEmpty", k=0), op("retry", count=1), op("scan", k=0), send(11), send(13),
                         event("fail", code=1)]),
    ("r_s36728", True, [event("demand", each=0, initial=4), op("replaceEmpty", k=5), op("retry", count=2), op("retry", count=0), op("tryMap", code=1,
                         k=-2, pred="lt"), send(4), send(6), send(6), send(4), send(15), request(3), send(11), FINISH]),
    ("r_s37339", False, [event("source", kind="current", value=-3), op("tryMap", code=1, k=-2, pred="lt"), op("dropFirst", count=0), op("buffer",
                         count=1, prefetch="keepFull", whenFull="dropOldest"), send(7), request(2), send(10), request(3), send(7), request(0),
                         send(9), FINISH, send(4)]),
    ("r_s39284", False, [event("demand", each=2, initial=2), op("replaceEmpty", k=5), op("replaceEmpty", k=0), op("retry", count=0), op("buffer",
                         count=1, prefetch="keepFull", whenFull="dropOldest"), send(12), send(6), send(1), send(16), send(-3), send(-4), request(3),
                         request(0), request(2)]),
]
# The case of the fuzz run of the seeds 40000 to 69999 that ended the simulator's host (README.md,
# "An element without demand"), as the generator with the rules up to X14 made it. No other case
# of that run held a retry after a replaceEmpty under a demand that runs out.
FUZZ_RUNS += [
    ("r_s49849", True, [event("demand", each=0, initial=0), event("source", kind="current", value=5), op("replaceEmpty", k=4), op("prepend",
                         values=[6, 0]), op("tryMap", code=1, k=0, pred="lt"), op("retry", count=2), op("dropFirst", count=0), request(3),
                         send(15), send(-4), FINISH]),
]
# Cases of the fuzz run of the seeds 70000 to 99999 (README.md, "An element without demand" and
# "Runs that did not record the same"), as the generator with the rules up to X14 made them: the
# one that ended the simulator's host (r_s94038), the one whose three runs did not record the same
# (r_s83169), and five around them that ran to their end and recorded the same on both sides.
FUZZ_RUNS += [
    ("r_s76174", False, [op("allSatisfy", pred="even"), op("replaceEmpty", k=4), op("replaceError", k=0), op("zip", side=1), op("scale",
                         k=-9223372036854775808), op("buffer", count=1, prefetch="byRequest", whenFull="dropOldest"), request(0), send(15, 1),
                         event("finish", to=1), send(-3), send(4, 1), request(), request(3), send(19), send(11), CANCEL]),
    ("r_s77644", False, [event("demand", each=1, initial=0), op("flatMap", values=[5, -1, 5]), op("scale", k=4), send(10), send(3), send(6),
                         send(-2), FINISH, request(2), send(-2), request()]),
    ("r_s78172", False, [event("source", kind="current", value=6), op("replaceEmpty", k=1), op("replaceError", k=4), send(12), send(-3), send(4),
                         send(4), request(1), send(9), send(5), send(1)]),
    ("r_s78489", False, [event("demand", each=1, initial=0), op("removeDuplicates"), op("flatMap", values=[5, -2, 6]), op("firstWhere", k=3,
                         pred="lt"), send(5), send(4611686018427387904), send(0), request(), send(7), FINISH]),
    ("r_s81174", False, [event("source", kind="current", value=9), op("replaceEmpty", k=4), op("replaceError", k=1), op("min"),
                         op("combineLatest", side=1), op("scan", k=9007199254740992), send(18), send(13), FINISH, CANCEL]),
    ("r_s83169", True, [event("demand", each=0, initial=0), op("flatMap", values=[8, 9, 6]), op("append", values=[3, 8]), send(17), send(-4),
                        send(-2), request(), send(-3), send(9223372036854775807), send(10), FINISH, CANCEL]),
    ("r_s94038", True, [event("source", kind="current", value=6), op("replaceEmpty", k=-1), op("replaceError", k=3), op("zip", side=1), send(15),
                        event("finish", to=1), send(14), event("finish", to=1), send(17), request(1), send(-4, 1), send(10), send(19, 1),
                        request(1)]),
]
OBSERVED += FUZZ_RUNS
# The cases above that ran to their end and that the rules keep out all the same: the generator
# cannot tell from a case that the subscriber has got its completion, what an operator after
# a collect with a count of zero asks it for, whether a tryMap throws for the value of the
# subject and the failure reaches the buffer, nor whether more is sent than the demand covers.
KEPT_OUT = {
    "s114", "s959", "s149", "s874", "rz_late_finish", "rz_prefix0_after", "c0_finish_req",
    "finish_tryMap", "finish_prefix", "finish_outputAt", "finish_retry", "finish_append", "finish_prepend",
    "r_s17734", "r_s19909", "r_s11714", "r_s15234", "r_s20517", "r_s30554",
}

TASKS = [
    {"seeds": (0, SEEDS)},
    {"seeds": (0, SEEDS)},
    {"seeds": (SEEDS - 7, 14)},
    {"batch": {"fuzz": 1, "module": "Combine", "cases": [{"id": name, "ops": ops} for name, ops, _ in FIXED]}},
] + [{"batch": {"fuzz": 1, "module": "Combine", "cases": [{"id": "unknown_" + what, "ops": ops}]}, "refused": True} for what, ops in REFUSED]
# The seeds of FUZZ_RUNS again, each alone: what the generator makes of them now.
TASKS += [{"seeds": (int(name[3:]), 1)} for name, _, _ in FUZZ_RUNS]
TASKS += [{"seeds": (start, SEEDS)} for start in EXTRA_RANGES]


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
        if kind == "subscribe" and "subscriber" not in item:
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
    cancelled = set()
    for item in ops:
        if item["op"] == "cancel":
            subscriber = item.get("subscriber", 0)
            if subscriber in cancelled:
                found.append("a second cancel of subscriber %d" % subscriber)
            cancelled.add(subscriber)
    return found


def is_upstream_end(item):
    return item["op"] in ("finish", "fail") and "to" not in item


PASSING = ("map", "scale", "filter", "compactMap", "scan")
PASSING_UNTIL_CANCELLED = ("tryMap", "prefix", "outputAt", "retry", "append", "prepend")
TAKING = ("buffer", "merge")
# Operators that hand an element on as it arrives, changed or not, or drop it (X13).
HANDING_ON = (
    "map", "scale", "filter", "compactMap", "tryMap", "removeDuplicates", "dropFirst", "dropWhile", "prefix", "prefixWhile", "scan",
    "replaceEmpty", "replaceError", "catch", "append", "prepend", "retry", "merge",
)


def retry_reached(names):
    """Whether a retry stands among these operators, the ones after a replaceEmpty, where X13 keeps
    it out: first or second, or behind operators that all hand their elements on."""
    for index, name in enumerate(names):
        if name == "retry":
            return True
        if name not in HANDING_ON:
            return "retry" in names[index + 1:2]
    return False


def zero_ends(names, cancelled):
    """Whether a request of zero made of the subscription of these operators over a subject ends
    the simulator's host (README.md, "A demand of zero")."""
    for name in reversed(names):
        if name in TAKING or (cancelled and name in PASSING_UNTIL_CANCELLED):
            return False
        if name not in PASSING + PASSING_UNTIL_CANCELLED:
            return True
    return True


def several_held(item):
    """Whether the operator is a flatMap without a count whose publishers have two values or more (X14)."""
    return item["name"] == "flatMap" and "count" not in item and len(item.get("values", ())) >= 2


def excluded(case):
    """What a case holds that the exclusion rules at the head of Generator.swift keep out of every case."""
    found = []
    ops = case["ops"]
    chain = [item for item in ops if item["op"] == "operator"]
    names = [item["name"] for item in chain]
    attached = not any(item["op"] == "subscribe" for item in ops)
    cancelled = counted = False
    # What the subscriber's first request finds: how many elements were sent before it, and
    # whether it asks for all of them (X14).
    sent_first, first_request = 0, None
    for item in ops:
        name = item.get("name")
        if name in ("delay", "debounce", "throttle", "timeout", "collectByTime", "collectByTimeOrCount") and not 1 <= item.get("ticks", 1) <= 1000:
            found.append("X19: a nonpositive or excessive time interval")
        if item["op"] == "advance" and not 0 <= item.get("ticks", 0) <= 1000:
            found.append("X19: a negative or excessive time advance")
        if attached and not cancelled and first_request is None:
            if item["op"] == "send" and "to" not in item:
                sent_first += 1
            if item["op"] == "request":
                first_request = item
        if item["op"] == "demand" and (item.get("initial", 0) < 0 or item.get("each", 0) < 0):
            found.append("X1: a demand below zero")
        if item["op"] == "request" and item.get("count", 0) < 0:
            found.append("X1: a request below zero")
        if item["op"] == "operator" and item.get("count", 0) < 0:
            rule = "X20" if name == "collectByTimeOrCount" else "X2 or X5"
            found.append("%s: a count of %s below zero" % (rule, name))
        if name == "outputIn" and (item.get("lower", 0) < 0 or item.get("count", 3) < item.get("lower", 0)):
            found.append("X18: a negative lower bound or reversed output range")
        if name == "outputAt" and item.get("count", 0) > INT_MAX - 2:
            found.append("X3: an index of outputAt above the greatest Int less two")
        if item["op"] == "request" and item.get("count") == 0 and any(name in names for name in ("flatMap", "catch", "tryCatch", "switchToLatest")):
            found.append("X4: a request of zero through flatMap, catch, tryCatch or switchToLatest")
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
    if any(item.get("name") == "collectByTimeOrCount" and item.get("count") == 0 for item in chain) and any(
        (item["op"] == "demand" and (item.get("initial", 0) > 0 or item.get("each", 0) > 0)) or
        (item["op"] == "request" and item.get("count", 0) > 0) for item in ops
    ):
        found.append("X20: a time-or-count collect with zero count and finite demand")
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
            and any(name in ("replaceError", "catch", "tryCatch") for name in names[names.index("replaceEmpty"):]):
        found.append("X11: a replaceEmpty before replaceError, catch or tryCatch under a limited demand")
    if any(item["name"] == "buffer" and item.get("count") == 0 and item.get("whenFull") == "dropOldest" for item in chain):
        found.append("X9: a buffer with a count of zero that drops the oldest element")
    source = next((item for item in ops if item["op"] == "source"), {})
    demand = next((item for item in ops if item["op"] == "demand"), {})
    if source.get("kind") == "current" and "tryMap" in names and any(
            item["name"] == "buffer" and item.get("prefetch", "byRequest") == "byRequest" for item in chain[names.index("tryMap") + 1:-1]):
        found.append("X12: a tryMap before a buffer that asks by request and has an operator after it, over a CurrentValueSubject")
    if source.get("kind") == "current" and "replaceEmpty" in names:
        behind = names[names.index("replaceEmpty"):]
        if "replaceError" in behind and "zip" in behind[behind.index("replaceError"):]:
            found.append("X15: a zip after a replaceError that stands after a replaceEmpty, over a CurrentValueSubject")
    if demand.get("initial") == 0 and chain and several_held(chain[0]) and sent_first >= 2 \
            and first_request is not None and "count" not in first_request:
        found.append("X14: a flatMap without a count and with several values as the first operator, sent several elements before an "
                     "unlimited first request under an initial demand of zero")
    if "initial" in demand and (demand["initial"] == 0 or demand.get("each", 0) == 0):
        for index, name in enumerate(names):
            if name == "replaceEmpty" and retry_reached(names[index + 1:]):
                found.append("X13: a retry after a replaceEmpty, second at most or behind operators that hand elements on, under a demand that runs out")
            if name == "replaceEmpty" and index + 1 < len(chain) and several_held(chain[index + 1]):
                found.append("X14: a flatMap without a count and with several values directly after a replaceEmpty under a demand that runs out")
    return found


def after(ops, first, then=lambda item: True):
    """Whether an event `then` holds for stands after one `first` holds for."""
    seen = False
    for item in ops:
        if seen and item["op"] in EVENTS and then(item):
            return True
        seen = seen or first(item)
    return False


def connection_variants(ops):
    """Event orderings with respect to actual attachments and live connections."""
    ids = {0} | {item["subscriber"] for item in ops if item["op"] == "subscriber" and "subscriber" in item}
    attached = ids - {item.get("subscriber", 0) for item in ops if item["op"] == "subscribe"}
    variants = set()
    sent = ended = cancelled = disconnected = has_connected = False
    live = 0
    for item in ops:
        kind = item["op"]
        target = item.get("subscriber", 0)
        if kind == "send":
            sent = True
        elif is_upstream_end(item):
            ended = True
        elif kind == "cancel" and target in attached:
            cancelled = True
        elif kind == "subscribe" and target in ids and target not in attached:
            if live:
                variants.add("late attachment while connected")
            attached.add(target)
        elif kind == "connect":
            if not has_connected:
                variants.add("connect after send" if sent else "connect before first send")
                if ended:
                    variants.add("connect after completion")
                if cancelled:
                    variants.add("connect after cancel")
                if not attached:
                    variants.add("connect before any attachment")
                has_connected = True
            if live:
                variants.add("two live connections")
            if disconnected:
                variants.add("reconnect after disconnect")
            live += 1
        elif kind == "disconnect" and live:
            variants.add("disconnect")
            disconnected = True
            live = 0
    return variants


def is_cancel(item):
    return item["op"] == "cancel"


# What some boundary case of the seeds must hold. Each mutation kind in Generator.swift
# is checked by its effect on the resulting case (a mutation can be overwritten by another).
COVERED = {
    "an operator count of zero": lambda ops: any(item["op"] == "operator" and item.get("name") in ("prefix", "dropFirst", "collect", "flatMap", "buffer") and item.get("count") == 0 for item in ops),
    "a huge value": lambda ops: any(item.get(key) in HUGE_VALUES for item in ops for key in ("value", "k")),
    "a huge operator count": lambda ops: any(item["op"] == "operator" and item.get("count") in (INT_MAX, 2 ** 62) for item in ops),
    "an empty array": lambda ops: any(item.get("values") == [] for item in ops),
    "no initial demand": lambda ops: any(item["op"] == "demand" and item.get("initial") == 0 for item in ops),
    "two subscribe events": lambda ops: sum(item["op"] == "subscribe" and item.get("subscriber", 0) == 0 for item in ops) > 1,
    "an event before a subscribe": lambda ops: after(ops, lambda item: item["op"] in EVENTS,
                                                     lambda item: item["op"] == "subscribe" and item.get("subscriber", 0) == 0),
    "a request of zero": lambda ops: any(item["op"] == "request" and item.get("count") == 0 for item in ops),
    "a collect with a count of zero": lambda ops: any(item.get("name") == "collect" and item.get("count") == 0 for item in ops),
    "a flatMap with a count of zero": lambda ops: any(item.get("name") == "flatMap" and item.get("count") == 0 for item in ops),
    "a buffer with a count of zero": lambda ops: any(item.get("name") == "buffer" and item.get("count") == 0 for item in ops),
    "a second end of the upstream": lambda ops: after(ops, is_upstream_end, is_upstream_end),
    "a second cancel": lambda ops: sum(is_cancel(item) and item.get("subscriber", 0) == 0 for item in ops) > 1,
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


# The rules that come from what the simulator did with a case.
RECORDED = ("X4", "X6", "X7", "X8", "X9", "X10", "X11", "X12", "X13", "X14", "X15")


def rules_against_the_record():
    """What `excluded` says of the cases the simulator has run that differs from what they did."""
    problems = []
    for name, ended, ops in TRIAL + OBSERVED:
        rules = [rule for rule in excluded({"ops": ops}) if rule.split(":")[0] in RECORDED]
        if ended and not rules:
            problems.append("no exclusion rule keeps out %s, which ended the simulator's host or did not record the same twice" % name)
        if not ended and bool(rules) != (name in KEPT_OUT):
            problems.append("%s ran to its end in the simulator and %s" % (name, "; ".join(rules) or "is in KEPT_OUT, but no rule keeps it out"))
    # CollectByTime.md, "Ended the process" and request_finite_zero_count. The latter
    # forwards zero upstream, which the subject case of X6 establishes as process-ending.
    collect_time = op("collectByTime", ticks=3)
    collect_count = op("collectByTimeOrCount", ticks=3, count=3)
    collect_zero = op("collectByTimeOrCount", ticks=3, count=0)
    collection_cases = [
        ("time request zero", [collect_time, request(0)], "X6"),
        ("time-or-count request zero", [collect_count, request(0)], "X6"),
        ("negative count", [op("collectByTimeOrCount", ticks=3, count=-1), request(2)], "X20"),
        ("zero count initial demand", [event("demand", initial=2), collect_zero], "X20"),
        ("zero count returned demand", [event("demand", each=2), collect_zero, send(1), advance(0)], "X20"),
        ("zero count explicit demand", [collect_zero, request(2)], "X20"),
        ("zero count unlimited", [collect_zero, send(1), advance(0)], None),
        ("positive count finite demand", [collect_count, request(2)], None),
        ("time finite demand", [collect_time, request(2)], None),
    ]
    for name, ops, rule in collection_cases:
        rules = [reason.split(":")[0] for reason in excluded({"ops": ops})]
        if rules != ([rule] if rule else []):
            problems.append(f"collection exclusion for {name}: expected {rule}, got {rules}")
    return problems


def verify(answers):
    problems = []
    (first, outcomes), (second, _), (third, _), (fixed, logs) = answers[:4]
    refusals = answers[4:4 + len(REFUSED)]
    again = answers[4 + len(REFUSED):4 + len(REFUSED) + len(FUZZ_RUNS)]
    extra = answers[4 + len(REFUSED) + len(FUZZ_RUNS):]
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
    for number, case in enumerate(first["cases"] + third["cases"][7:]):
        if case.get("id") != "s%d" % number or case.get("seed") != number or case.get("class") != ("boundary" if number % 5 == 4 else "valid"):
            problems.append("the case of the seed %d is %r of the class %r" % (number, case.get("id"), case.get("class")))
            continue
        beyond = beyond_valid(case)
        boundary += case["class"] == "boundary" and number < SEEDS
        if (case["class"] == "boundary") != bool(beyond):
            problems.append("the %s case %s holds %s" % (case["class"], case["id"], "; ".join(beyond) or "nothing a valid case does not hold"))
        problems += ["the case %s breaks an exclusion rule: %s" % (case["id"], rule) for rule in excluded(case)]
    # The seeds of the fuzz runs: a case the rules keep out is no longer made, and one that ran to
    # its end and that no rule keeps out still is, so that a rule keeps out no more than it says.
    # (A seed whose case a later change of the generator replaces leaves FUZZ_RUNS with that change.)
    if len(again) != len(FUZZ_RUNS):
        problems.append("%d of the %d seeds of the fuzz runs were generated again" % (len(again), len(FUZZ_RUNS)))
    for (name, _, recorded), (batch, _) in zip(FUZZ_RUNS, again):
        seed = int(name[3:])
        cases = batch.get("cases") if isinstance(batch, dict) else None
        if not isinstance(cases, list) or len(cases) != 1 or cases[0].get("id") != "s%d" % seed or not isinstance(cases[0].get("ops"), list):
            problems.append("the generator gave no case s%d for the seed alone" % seed)
            continue
        case = cases[0]
        kept_out = [rule for rule in excluded({"ops": recorded}) if rule.split(":")[0] in RECORDED]
        if not kept_out and case["ops"] != recorded:
            problems.append("the generator no longer makes the case %s, which ran to its end in the simulator and which no rule keeps out" % case["id"])
        problems += ["the case %s breaks an exclusion rule: %s" % (case["id"], rule) for rule in excluded(case)]
        if (case.get("class") == "boundary") != bool(beyond_valid(case)) or case.get("class") != ("boundary" if seed % 5 == 4 else "valid"):
            problems.append("the case %s of the class %r holds %s" % (case["id"], case.get("class"), "; ".join(beyond_valid(case)) or "nothing a valid case does not hold"))
    if boundary * 5 != SEEDS:
        problems.append("%d of %d cases are boundary cases, not one in five" % (boundary, SEEDS))
    generated = [case["ops"] for case in first["cases"] if isinstance(case.get("ops"), list)]
    valid = [case["ops"] for case in first["cases"] if case.get("class") == "valid" and case.get("ops")]
    boundaries = [case["ops"] for case in first["cases"] if case.get("class") == "boundary" and isinstance(case.get("ops"), list)]
    for what, holds in COVERED.items():
        if not any(holds(ops) for ops in boundaries):
            problems.append("no boundary case of %d seeds holds %s" % (SEEDS, what))
    for what, (least, holds) in COVERED_VALID.items():
        share = sum(bool(holds(ops)) for ops in valid) * 100 / max(len(valid), 1)
        if share < least:
            problems.append("%.1f%% of the valid cases hold %s, not %d%% or more" % (share, what, least))
    # Count only the fixed range, and distinguish operator names from top-level operations.
    seen_ops = {item["op"] for ops in generated for item in ops}
    seen_operators = {item["name"] for ops in generated for item in ops if item["op"] == "operator"}
    seen_sources = {item["kind"] for ops in generated for item in ops if item["op"] == "source"}
    seen_subscribers = {item["kind"] for ops in generated for item in ops if item["op"] == "subscriber"}
    for expected, seen, label in ((set(SOURCES), seen_sources, "source"),
                                  (set(SUBSCRIBERS), seen_subscribers, "subscriber"),
                                  (set(SETUP + EVENTS + ("operator",)), seen_ops, "operation"),
                                  (set(OPERATORS), seen_operators, "operator")):
        for name in sorted(expected - seen):
            problems.append("no case of %d seeds holds %s %s" % (SEEDS, label, name))
        for name in sorted(seen - expected):
            problems.append("the generator made %s %s, which README.md does not list" % (label, name))
    expanded = list(generated)
    expanded_valid = list(valid)
    expanded_boundaries = list(boundaries)
    if len(extra) != len(EXTRA_RANGES):
        problems.append("missing supplementary generator ranges")
    for start, (batch, records) in zip(EXTRA_RANGES, extra):
        cases = batch["cases"]
        if len(cases) != SEEDS or set(records) != {case["id"] for case in cases}:
            problems.append("incomplete supplementary generator range %d" % start)
        for seed, case in enumerate(cases, start):
            if case.get("id") != "s%d" % seed or case.get("seed") != seed or case.get("class") != ("boundary" if seed % 5 == 4 else "valid"):
                problems.append("wrong case of seed %d" % seed)
            if (case.get("class") == "boundary") != bool(beyond_valid(case)):
                problems.append("wrong boundary classification of seed %d" % seed)
            problems += ["the case %s breaks an exclusion rule: %s" % (case["id"], rule) for rule in excluded(case)]
            expanded.append(case["ops"])
            if case["class"] == "valid":
                expanded_valid.append(case["ops"])
            else:
                expanded_boundaries.append(case["ops"])
    def single_subject_operator(ops):
        chain = [item["name"] for item in ops if item["op"] == "operator"]
        if len(chain) != 1 or chain[0] not in SINGLE_OPERATORS:
            return None
        if any(item["op"] == "subscriber" or
               (item["op"] == "source" and item["kind"] not in ("passthrough", "current")) for item in ops):
            return None
        return chain[0]

    singles = [ops for ops in expanded_valid if single_subject_operator(ops)]
    for missing in sorted(set(SINGLE_OPERATORS) - {single_subject_operator(ops) for ops in singles}):
        problems.append("no valid case holds " + missing + " alone over an integer subject with the recording subscriber")
    for source in ("passthrough", "current"):
        if not any(next((item["kind"] for item in ops if item["op"] == "source"), "passthrough") == source
                   and any(item["op"] == "demand" and "initial" in item for item in ops) for ops in singles):
            problems.append("no valid single-operator case over " + source + " has limited initial demand")
    single_boundaries = [ops for ops in expanded_boundaries if single_subject_operator(ops)]
    # X8 requires another operator before a zero-count flatMap, so the individual
    # zero-count operator requirements above apply to the full boundary population.
    for what in ("an operator count of zero", "a huge value", "a huge operator count", "an empty array",
                 "no initial demand", "two subscribe events", "an event before a subscribe", "a request of zero",
                 "a second end of the upstream", "a second cancel"):
        if not any(COVERED[what](ops) for ops in single_boundaries):
            problems.append("no single-operator boundary case holds " + what)
    variant_requirements = {
        "a text source with text sends": lambda ops: any(item.get("kind") == "text" for item in ops)
        and any(item["op"] == "send" and "text" in item for item in ops),
        "a text source with failure": lambda ops: any(item.get("kind") == "text" for item in ops)
        and any(item["op"] == "fail" for item in ops),
        "an empty output range": lambda ops: any(item.get("name") == "outputIn" and item.get("lower") == item.get("count") for item in ops),
        "a nonempty output range": lambda ops: any(item.get("name") == "outputIn" and item["lower"] < item["count"] for item in ops),
    }
    for name in ("tryCatch", "tryFilter", "tryCompactMap", "tryRemoveDuplicates", "tryDropWhile", "tryPrefixWhile",
                 "tryFirstWhere", "tryLastWhere", "tryAllSatisfy", "tryContains", "tryMin", "tryMax", "tryReduce", "tryScan", "encode"):
        for throws in (False, True):
            variant_requirements[f"{name} with throwOn {'present' if throws else 'absent'}"] = (
                lambda ops, name=name, throws=throws: any(item.get("name") == name and ("throwOn" in item) == throws for item in ops)
            )
    for description, matches in variant_requirements.items():
        if not any(matches(ops) for ops in expanded):
            problems.append("no generated case holds " + description)
    for name in TIMED:
        for population, cases in (("valid", expanded_valid), ("boundary", expanded_boundaries)):
            if not any(any(item.get("name") == name for item in ops)
                       and any(item["op"] == "advance" for item in ops) for ops in cases):
                problems.append(f"no {population} {name} case advances time")
    if not any(any(item.get("name") == "collectByTimeOrCount" and item.get("count") == 0 for item in ops)
               for ops in expanded_boundaries):
        problems.append("no boundary time-or-count collect with count zero")
    for count in (1, 2, 3):
        if not any(any(item.get("name") == "collectByTimeOrCount" and item.get("count") == count for item in ops)
                   for ops in expanded_valid):
            problems.append(f"no valid time-or-count collect with count {count}")
    for name in ("collectByTime", "collectByTimeOrCount"):
        if not any(any(item.get("name") == name for item in ops)
                   and any(item["op"] == "demand" and item.get("initial", 0) > 0 for item in ops)
                   for ops in expanded_valid):
            problems.append(f"no valid {name} case with finite initial demand")
    for latest in (False, True):
        if not any(any(item.get("name") == "throttle" and item.get("latest") is latest for item in ops)
                   for ops in expanded):
            problems.append(f"no throttle case with latest={latest}")
    for custom in (False, True):
        if not any(any(item.get("name") == "timeout" and ("code" in item) == custom for item in ops)
                   for ops in expanded):
            problems.append(f"no timeout case with customError={'present' if custom else 'absent'}")
    subscriber_variants = {
        "three subscribers": lambda ops: sum(item["op"] == "subscriber" and "subscriber" in item for item in ops) >= 2,
        "numbered request": lambda ops: any(item["op"] == "request" and "subscriber" in item for item in ops),
        "numbered cancel": lambda ops: any(item["op"] == "cancel" and "subscriber" in item for item in ops),
        "independent requests and cancels": lambda ops: all(
            {item.get("subscriber") for item in ops if item["op"] == event} >= {1, 2}
            for event in ("request", "cancel")),
        "independent demand setup": lambda ops: {item.get("subscriber") for item in ops if item["op"] == "demand" and "initial" in item} >= {1, 2},
        "autoconnect after an upstream send": lambda ops: any(item.get("name") == "autoconnect" for item in ops)
        and after(ops, lambda item: item["op"] == "send", lambda item: item["op"] == "subscribe" and "subscriber" not in item),
        "late numbered subscribe": lambda ops: any(item["op"] == "subscribe" and "subscriber" in item for item in ops),
        "connect after send": lambda ops: after(ops, lambda item: item["op"] == "send", lambda item: item["op"] == "connect"),
        "disconnect": lambda ops: any(item["op"] == "disconnect" for item in ops),
    }
    for name in ("merge", "zip", "combineLatest"):
        for arity in (range(3, 10) if name == "merge" else (3, 4)):
            subscriber_variants[f"{name} of {arity}"] = lambda ops, name=name, arity=arity: any(
                item.get("name") == name and len(item.get("sides", [])) == arity - 1 for item in ops)
    subscriber_variants["merge many"] = lambda ops: any(item.get("name") == "merge" and len(item.get("sides", [])) >= 8 for item in ops)
    for description, matches in subscriber_variants.items():
        if not any(matches(ops) for ops in expanded):
            problems.append("no generated case holds " + description)
    connection_requirements = {
        "connect before first send", "connect after send", "connect after completion",
        "connect after cancel", "connect before any attachment", "late attachment while connected",
        "two live connections", "disconnect", "reconnect after disconnect",
    }
    for name in ("multicast", "makeConnectable"):
        covered = set()
        for ops in expanded:
            if any(item.get("name") == name for item in ops):
                covered.update(connection_variants(ops))
        for missing in sorted(connection_requirements - covered):
            problems.append("no generated %s case holds %s" % (name, missing))
    source_variants = {
        "pending future": lambda item: item["kind"] == "future" and "value" not in item and "code" not in item,
        "successful future": lambda item: item["kind"] == "future" and "value" in item,
        "failed future": lambda item: item["kind"] == "future" and "code" in item,
        "completing empty": lambda item: item["kind"] == "empty" and item.get("completeImmediately") is True,
        "pending empty": lambda item: item["kind"] == "empty" and item.get("completeImmediately") is False,
        "finished record": lambda item: item["kind"] == "record" and "code" not in item,
        "failed record": lambda item: item["kind"] == "record" and "code" in item,
    }
    for description, matches in source_variants.items():
        if not any(matches(item) for ops in generated for item in ops if item["op"] == "source"):
            problems.append("no generated source is a " + description)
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
