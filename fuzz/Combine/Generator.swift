// SPDX-License-Identifier: Apache-2.0
// The generator of the Combine fuzzer (PROMPT.md §7.7). It runs on Linux only, as a function of
// the probe stage: it reads {"fuzz": 1, "module": "Combine", "generate": {"start", "count"}} from
// the file NASHI_PROBE_INPUT names and records one case for each seed start ..< start + count.
// A case depends on its seed alone, so any range gives a seed the same case. One seed in five
// (seed mod 5 == 4) gives a boundary case, the others a valid one.
// fuzz/Combine/README.md states the operations and what "valid" and "boundary" hold.
//
// Exclusion rules. An input that ends the simulator's process is not generated (§7.7); each rule
// names where the precondition is recorded. `breaksRule` decides X4 and X6 to X15 for a whole
// case; the others hold by the numbers and event semantics a case is made of. X14 keeps out an input whose runs in
// the simulator did not record the same, which no record can be compared with.
//   X1  no demand below zero, as an initial demand, a returned demand, or a request
//       (docs/spec/Combine/Protocols.md: `Subscribers.Demand.max(_:)` with a negative count).
//   X2  no count below zero for prefix, dropFirst, outputAt, collect, or buffer
//       (docs/spec/Combine/SequenceOperators.md, "Ended the process"; Reducing.md and
//       Buffering.md, a limited request with a negative count).
//   X3  no index of outputAt above the greatest Int less two (SequenceOperators.md).
//   X4  no request of zero through a chain that holds flatMap, catch, tryCatch or switchToLatest
//       (docs/spec/Combine/Flattening.md F27, ErrorHandling.md C19, Flattening.md S23).
//   X5  no count of retry below zero: such a retry never runs out (ErrorHandling.md), and a
//       subject that has failed fails every new subscriber, so the case would not end.
//   X6  no request of zero that reaches a subscription which does not take one
//       (fuzz/Combine/README.md, "A demand of zero": the fuzz run of the seeds 0 to 999;
//       Just and Future: docs/spec/Combine/Sink.md and Future.md, "Ended the process").
//   X7  no collect with a count of zero that is asked for a number of arrays, unless the
//       operators before it take a request of zero (README.md, the same section).
//   X8  no flatMap with a count of zero, unless the operators before it take a request of zero
//       (README.md, the same section).
//   X9  no buffer with a count of zero that drops the oldest element
//       (docs/spec/Combine/Buffering.md, B38; README.md, the same section).
//   X10 no buffer with a count of zero that keeps itself full, unless the operators before it
//       take a request of zero (Buffering.md: it asks the upstream for its size; README.md).
//   X11 no replaceEmpty before replaceError, catch or tryCatch under a limited demand: it hands on
//       elements that were not asked for (docs/spec/Combine/Filtering.md and ErrorHandling.md,
//       an element without demand; README.md, "An element without demand").
//   X12 no tryMap before a buffer that asks by request and has an operator after it, over a
//       CurrentValueSubject. Observed (README.md, "A failure before the subscription"): in
//       s14256 the tryMap threw for the subject's value while the buffer was being subscribed,
//       and the host ended as the subscriber was attached, with removeDuplicates and filter
//       after the buffer; in s8200, where such a buffer stands last, the
//       subscriber of the case got the failure before its subscription and the case ran to its
//       end; a buffer that keeps itself full handed the subscription on first (s949, s37339).
//   X13 no retry after a replaceEmpty with one operator or none between them, or with any
//       number of operators between them that each hand an element on as it arrives
//       (`handingOn`), under a demand that runs out: an initial demand of zero, or a limited
//       one with a returned demand of zero. Observed (README.md, "An element without demand"):
//       s33950, s36602, and s36728, each with a returned demand of zero, ended the host at an
//       element sent after the demand was used up, which replaceEmpty handed on and retry had
//       no demand for (ErrorHandling.md); s49849, with an initial demand of zero and prepend
//       and tryMap between the two, ended the host; 19 cases with these operators whose demand
//       does not run out ran to their end, as did s25540 with allSatisfy and map between.
//   X14 no flatMap without a count and with two values or more directly after a replaceEmpty,
//       under a demand that runs out; nor as the first operator, under an initial demand of
//       zero, when two elements or more are sent before the first request and that request is
//       unlimited. Observed
//       (README.md, "Runs that did not record the same"): the three runs of s25786 in the
//       simulator did not record the same, and neither did those of s83169; in each the flatMap
//       held values of three publishers that no demand had covered when everything was asked for.
//   X15 no zip after a replaceError that stands after a replaceEmpty, over a CurrentValueSubject.
//       Observed (README.md, "An element without demand"): s94038, which has no demand
//       operation and so passed X11, ended the host; zip asks its upstream for nothing while
//       it is being subscribed (docs/spec/Combine/Combining.md). The same operators over a
//       PassthroughSubject (s76174) and the two without the zip over a CurrentValueSubject
//       (s78172) ran to their end.
//   X16 no latest inner publisher that sends an element beyond demand, or ends before giving
//       its subscription (Flattening.md, "Ended the process", switchToLatest). Inner publishers
//       in this format are passthrough subjects; their subscriptions enforce those conditions.
//   X17 no attachment to an autoconnect during its own connect call (Connectable.md,
//       "Ended the process"). Events are sequential and subscribers never attach from a callback.
//   X18 no negative lower bound or reversed bounds for output(in:) (SequenceOperators.md,
//       "Ended the process" and Swift's range construction).
//   X19 timed intervals are positive, and the clock queues every action until advance.
//       Timeout must hand over its subscription before a timer action runs (Timing.md, "Ended the process").
//   X20 time-or-count collects use nonnegative counts. Zero is generated only without finite
//       initial, returned, or explicit positive demand: it forwards zero to the subject
//       (CollectByTime.md, request_finite_zero_count; README.md, "A demand of zero").
//       X6 also excludes explicit zero requests to either time collection strategy.
import Foundation
import ProbeKit

func probe_Combine_Fuzz_Generator(_ r: Recorder) {
    let request = CombineFuzzGenerator.request()
    r.record("fuzz", ["format": 1, "module": "Combine", "generated": request.count])
    for offset in 0..<request.count {
        let item = CombineFuzzGenerator.make(seed: request.start + offset)
        r.record("case s\(request.start + offset)", item)
    }
}

/// SplitMix64: the same sequence for the same seed wherever it runs.
private struct CombineFuzzRandom {
    var state: UInt64

    init(seed: Int) {
        state = UInt64(bitPattern: Int64(seed)) &* 0x2545_F491_4F6C_DD1D &+ 0x1234_5678_9ABC_DEF1
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// 0 ..< bound, for a bound above 0.
    mutating func below(_ bound: Int) -> Int {
        Int(next() % UInt64(bound))
    }

    mutating func between(_ low: Int, _ high: Int) -> Int {
        low + below(high - low + 1)
    }

    mutating func chance(_ percent: Int) -> Bool {
        below(100) < percent
    }

    mutating func pick<Element>(_ elements: [Element]) -> Element {
        elements[below(elements.count)]
    }
}

private struct CombineFuzzRequest: Decodable {
    struct Range: Decodable {
        var start: Int
        var count: Int
    }

    var fuzz: Int
    var module: String
    var generate: Range
}

private enum CombineFuzzGenerator {
    typealias Op = [String: Any]

    static let maxCount = 100_000
    static let huge: [Int] = [Int.max, Int.min, 1 << 62, -(1 << 62), 1 << 53, Int.max - 1]
    /// Operators whose `count` is zero or huge in a boundary case only (X2, X3, X5 bound the rest;
    /// an index of outputAt and a count of retry may be zero in a valid case).
    static let zeroCounted = ["prefix", "dropFirst", "collect", "buffer", "flatMap"]
    static let hugeCounted = ["prefix", "dropFirst", "outputAt", "buffer", "flatMap"]
    static let listed = ["append", "prepend", "flatMap"]

    static func unusable(_ message: String) -> Never {
        fatalError("NashiFuzz: unusable input: \(message)")
    }

    static func request() -> (start: Int, count: Int) {
        guard let path = ProcessInfo.processInfo.environment["NASHI_PROBE_INPUT"] else {
            unusable("NASHI_PROBE_INPUT is not set")
        }
        guard let data = FileManager.default.contents(atPath: path) else {
            unusable("the file NASHI_PROBE_INPUT names cannot be read")
        }
        let request: CombineFuzzRequest
        do {
            request = try JSONDecoder().decode(CombineFuzzRequest.self, from: data)
        } catch {
            unusable("the request cannot be decoded: \(error)")
        }
        let range = request.generate
        guard request.fuzz == 1, request.module == "Combine" else {
            unusable("the request is not of format 1 for the module Combine")
        }
        guard range.start >= 0, range.count >= 1, range.count <= maxCount, range.start <= Int.max - maxCount else {
            unusable("the seeds are start >= 0 and 1...\(maxCount) of them")
        }
        return (range.start, range.count)
    }

    static func isBoundary(seed: Int) -> Bool {
        seed % 5 == 4
    }

    static func make(seed: Int) -> [String: Any] {
        var random = CombineFuzzRandom(seed: seed)
        var ops = validCase(&random)
        let boundary = isBoundary(seed: seed)
        if !ops.contains(where: { kind($0) == "operator" }) {
            var family = random
            if family.chance(35) {
                ops = subscriberCase(boundary: boundary, &random)
            } else {
                ops = sourceCase(ops, boundary: boundary, &random)
            }
        } else {
            let original = ops
            if boundary {
                // The first mutation always applies; a second one sometimes joins it.
                mutate(&ops, &random)
                if random.chance(40) {
                    mutate(&ops, &random)
                }
            }
            if original.filter({ kind($0) == "operator" }).count == 1 &&
                ops.filter({ kind($0) == "operator" }).count == 1 {
                if random.chance(boundary ? 25 : 65) {
                    ops = variantCase(original, boundary: boundary, &random)
                } else if random.chance(45) {
                    ops = timeCase(original, boundary: boundary, &random)
                }
            }
        }
        return ["id": "s\(seed)", "seed": seed, "class": boundary ? "boundary" : "valid", "ops": ops]
    }

    static let timed = ["delay", "debounce", "throttle", "timeout", "receiveOn", "subscribeOn", "measureInterval", "collectByTime", "collectByTimeOrCount"]

    static func timeCase(_ original: [Op], boundary: Bool, _ random: inout CombineFuzzRandom) -> [Op] {
        let name = random.pick(timed)
        var op: Op = ["op": "operator", "name": name]
        if ["delay", "debounce", "throttle", "timeout", "collectByTime", "collectByTimeOrCount"].contains(name) {
            op["ticks"] = random.between(1, 5)
        }
        if name == "collectByTimeOrCount" {
            op["count"] = random.between(1, 3)
            if boundary && !original.contains(where: { item in
                (kind(item) == "demand" && ((item["initial"] as? Int ?? 0) > 0 || (item["each"] as? Int ?? 0) > 0)) ||
                (kind(item) == "request" && (count(item) ?? 0) > 0)
            }) && random.chance(50) {
                op["count"] = 0
            }
        }
        if name == "throttle" { op["latest"] = random.chance(50) }
        if name == "timeout" && random.chance(50) { op["code"] = random.between(1, 3) }
        var ops = [op]
        if let demand = original.first(where: { kind($0) == "demand" }) { ops.insert(demand, at: 0) }
        if boundary { ops.append(["op": "subscribe"]) }
        for event in original where isEvent(event) && event["to"] == nil {
            if random.chance(70) { ops.append(["op": "advance", "ticks": random.between(0, 6)]) }
            ops.append(event)
        }
        ops.append(["op": "advance", "ticks": random.between(0, 6)])
        return ops
    }

    static let variants = ["stringMap", "mapError", "setFailureType", "tryCatch", "replaceNil",
        "ignoreOutput", "removeDuplicatesBy", "tryRemoveDuplicates", "tryFilter", "tryCompactMap",
        "tryDropWhile", "tryPrefixWhile", "tryFirstWhere", "tryLastWhere", "tryAllSatisfy",
        "tryContains", "tryMin", "tryMax", "tryReduce", "tryScan", "outputIn", "encode", "decode",
        "handleEvents", "print"]

    /// Isolate the new operators over a passthrough subject while exercising their demand,
    /// error and completion paths. X4 and X6 exclude requests of zero, and the range is
    /// nonnegative and ordered (SequenceOperators.md, "Ended the process").
    static func variantCase(_ original: [Op], boundary: Bool, _ random: inout CombineFuzzRandom) -> [Op] {
        let name = random.pick(variants)
        var op: Op = ["op": "operator", "name": name, "k": random.between(-3, 5)]
        if name == "outputIn" {
            let lower = random.between(0, 2)
            op["lower"] = lower
            op["count"] = random.between(lower, 3)
        } else {
            predicate(&random, into: &op)
            if (name.hasPrefix("try") || name == "encode") && random.chance(60) {
                op["throwOn"] = random.between(1, 3)
                op["code"] = random.between(1, 3)
            }
        }
        var ops: [Op] = [op]
        if let demand = original.first(where: { kind($0) == "demand" }) { ops.insert(demand, at: 0) }
        let typed = name != "print" && random.chance(30)
        if typed { ops.insert(["op": "source", "kind": "text"], at: 0) }
        for var event in original where isEvent(event) && event["to"] == nil {
            if typed && kind(event) == "send" {
                event["text"] = random.pick(["", "a", "ab", "abc", "abcd", "hello"])
            }
            ops.append(event)
        }
        if boundary { ops.insert(["op": "subscribe"], at: random.between(firstEvent(ops), ops.count)) }
        return ops
    }

    // ---- valid cases ----

    static func predicate(_ random: inout CombineFuzzRandom, into op: inout Op) {
        if random.chance(60) {
            op["pred"] = "lt"
            op["k"] = random.between(-2, 6)
        } else {
            op["pred"] = "even"
        }
    }

    static func values(_ random: inout CombineFuzzRandom) -> [Int] {
        (0..<random.between(1, 3)).map { _ in random.between(-3, 9) }
    }

    static func validOperator(_ random: inout CombineFuzzRandom, side: inout Int) -> Op {
        let names = [
            "map", "scale", "filter", "compactMap", "tryMap", "removeDuplicates", "dropFirst", "dropWhile", "prefix",
            "prefixWhile", "first", "firstWhere", "last", "lastWhere", "outputAt", "count", "min", "max", "reduce", "scan",
            "replaceEmpty", "replaceError", "catch", "append", "prepend", "collect", "flatMap", "buffer", "retry",
            "allSatisfy", "contains", "merge", "zip", "combineLatest",
        ]
        let name = random.pick(names)
        var op: Op = ["op": "operator", "name": name]
        switch name {
        case "map", "scale", "reduce", "scan", "replaceEmpty", "replaceError", "catch", "contains":
            op["k"] = random.between(-3, 5)
        case "filter", "compactMap", "dropWhile", "prefixWhile", "firstWhere", "lastWhere", "allSatisfy":
            predicate(&random, into: &op)
        case "tryMap":
            predicate(&random, into: &op)
            op["code"] = random.between(1, 3)
        case "dropFirst", "prefix":
            op["count"] = random.between(1, 3)
        case "outputAt":
            op["count"] = random.between(0, 3)
        case "collect":
            if random.chance(70) {
                op["count"] = random.between(1, 3)
            }
        case "append", "prepend":
            op["values"] = values(&random)
        case "flatMap":
            op["values"] = values(&random)
            if random.chance(40) {
                op["count"] = random.between(1, 2)
            }
        case "buffer":
            op["count"] = random.between(1, 3)
            op["prefetch"] = random.pick(["keepFull", "byRequest"])
            op["whenFull"] = random.pick(["dropNewest", "dropOldest"])
        case "retry":
            op["count"] = random.between(0, 2)
        case "merge", "zip", "combineLatest":
            side += 1
            op["side"] = side
        default:
            break
        }
        return op
    }

    static func validCase(_ random: inout CombineFuzzRandom) -> [Op] {
        var source: [Op] = []
        if random.chance(15) {
            source.append(["op": "source", "kind": "current", "value": random.between(-3, 9)])
        }
        var sides = 0
        let chain = (0..<random.between(0, 4)).map { _ in validOperator(&random, side: &sides) }
        var ops = breaksRule(source + chain) ? [] : source  // X12, X15
        if random.chance(40) {
            var demand: Op = ["op": "demand", "each": random.between(0, 2)]
            if random.chance(70) {
                demand["initial"] = random.between(1, 4)
            }
            if !breaksRule(chain + [demand]) {  // X11, X13, X14
                ops.append(demand)
            }
        }
        ops += chain
        var events: [Op] = []
        for _ in 0..<random.between(1, 10) {
            let roll = random.below(100)
            var event: Op
            if roll < 72 {
                event = ["op": "send", "value": random.between(-5, 20)]
                if sides > 0 && random.chance(35) {
                    event["to"] = random.between(1, sides)
                }
            } else if roll < 88 {
                event = ["op": "request"]
                if random.chance(75) {
                    event["count"] = random.between(1, 3)
                }
            } else if sides > 0 {
                event = ["op": "finish", "to": random.between(1, sides)]
            } else {
                event = ["op": "send", "value": random.between(-5, 20)]
            }
            events.append(event)
        }
        // The upstream ends at most once and the subscriber cancels at most once; half of the
        // time each is the last event so far, otherwise it stands anywhere among them.
        if random.chance(70) {
            let end: Op = random.chance(75) ? ["op": "finish"] : ["op": "fail", "code": random.between(1, 3)]
            events.insert(end, at: place(&random, in: events))
        }
        if random.chance(25) {
            events.insert(["op": "cancel"], at: place(&random, in: events))
        }
        return ops + events
    }

    /// Exercise standalone sources and simple projections without changing the random draws
    /// for the existing operator chains. Requests of zero are excluded from this family:
    /// Just and Future terminate on them (Sink.md and Future.md, "Ended the process").
    static func sourceCase(_ original: [Op], boundary: Bool, _ random: inout CombineFuzzRandom) -> [Op] {
        let sourceKind = random.pick(["passthrough", "current", "published", "assignPublished", "future",
                                      "deferred", "just", "empty", "fail", "record", "sequence"])
        var source: Op = ["op": "source", "kind": sourceKind]
        switch sourceKind {
        case "current", "published", "assignPublished", "just":
            source["value"] = random.between(-3, 9)
        case "future":
            switch random.below(3) {
            case 0: source["value"] = random.between(-3, 9)
            case 1: source["code"] = random.between(1, 3)
            default: break
            }
        case "record", "sequence", "deferred":
            source["values"] = values(&random)
            if sourceKind == "record" && random.chance(50) { source["code"] = random.between(1, 3) }
        case "empty": source["completeImmediately"] = random.chance(50)
        case "fail": source["code"] = random.between(1, 3)
        default: break
        }
        let subscriber = random.pick(["recording", "sink", "assign"])
        var ops = [source, ["op": "subscriber", "kind": subscriber]]
        if subscriber == "recording", let demand = original.first(where: { kind($0) == "demand" }) {
            ops.append(demand)
        }
        if random.chance(50) {
            ops.append(["op": "operator", "name": "map", "k": random.between(-3, 5)])
        }
        ops += original.filter { isEvent($0) }
        if boundary {
            if source["values"] != nil && random.chance(50) {
                ops[0]["values"] = [Int]()
            } else {
                ops.insert(["op": "subscribe"], at: random.between(firstEvent(ops), ops.count))
            }
        }
        return ops
    }

    /// Independently driven subject chains. Sequential events cannot reenter autoconnect's
    /// connect(), and requests are positive (Flattening.md S23).
    static func subscriberCase(boundary: Bool, _ random: inout CombineFuzzRandom) -> [Op] {
        let name = random.pick(["map", "share", "multicast", "makeConnectable", "autoconnect",
                                "switchToLatest", "merge", "zip", "combineLatest", "appendPublisher",
                                "prependPublisher", "dropUntilOutput", "prefixUntilOutput"])
        var op: Op = ["op": "operator", "name": name]
        var events: [Op] = []
        func send(_ value: Int, to: Int = 0) -> Op {
            ["op": "send", "value": value, "to": to]
        }
        func finish(_ to: Int = 0) -> Op {
            to == 0 ? ["op": "finish"] : ["op": "finish", "to": to]
        }
        let a = random.between(1, 9)
        let b = random.between(1, 9)
        switch name {
        case "switchToLatest":
            op["sides"] = [1, 2]
            events = [send(1), send(a, to: 1), send(2), send(a, to: 1), send(b, to: 2), finish(2)]
        case "merge", "zip", "combineLatest":
            let arity = random.between(3, name == "merge" ? 9 : 4)
            let sides = Array(1..<arity)
            op["sides"] = sides
            events = [send(a)] + sides.map { send(b, to: $0) }
            events += [send(b)] + sides.map { send(a, to: $0) }
        case "appendPublisher":
            events = [send(a, to: 1), send(b), finish(), send(a, to: 1), finish(1)]
        case "prependPublisher":
            events = [send(a), send(b, to: 1), finish(1), send(a)]
        case "dropUntilOutput", "prefixUntilOutput":
            events = [send(a), send(b, to: 1), send(b)]
        default:
            op["k"] = random.between(-3, 5)
            events = [send(a), send(b)]
        }
        // Each trace has its own event markers so cross-subscriber ordering is not compared.
        var ops: [Op] = [["op": "subscriber", "subscriber": 1, "kind": "recording"],
                         ["op": "demand", "subscriber": 1, "initial": boundary ? 0 : random.between(1, 4),
                          "each": random.between(0, 2)], op]
        let third = random.chance(50)
        if third {
            ops.append(["op": "subscriber", "subscriber": 2, "kind": "recording"])
            ops.append(["op": "demand", "subscriber": 2, "initial": random.between(1, 4), "each": random.between(0, 2)])
        }
        let connectable = name == "multicast" || name == "makeConnectable"
        if boundary && connectable {
            let position = random.between(0, 1)
            events.insert(["op": "connect"], at: position)
            events.insert(["op": "subscribe"], at: position + 1)
            events.insert(["op": "subscribe", "subscriber": 1], at: position + 2)
            if third { events.insert(["op": "subscribe", "subscriber": 2], at: position + 3) }
        } else if boundary && name == "autoconnect" {
            // No subscriber is attached for the first send.
            events.insert(["op": "subscribe"], at: 1)
            events.insert(["op": "subscribe", "subscriber": 1], at: 2)
            if third { events.insert(["op": "subscribe", "subscriber": 2], at: 3) }
        } else if random.chance(50) {
            events.insert(["op": "subscribe", "subscriber": 1], at: 1)
        }
        events += [["op": "request", "subscriber": 1, "count": 2], send(a),
                   ["op": "cancel", "subscriber": 1]]
        let afterFirstCancel = events.count
        events.append(send(b))
        if third {
            events += [["op": "request", "subscriber": 2, "count": 1], send(a),
                       ["op": "cancel", "subscriber": 2], send(b)]
        }
        if connectable {
            if !boundary {
                // In addition to connecting before or between sends, connect after a
                // downstream cancellation or after the upstream has finished.
                let position: Int
                switch random.below(4) {
                case 0: position = 0
                case 1: position = 1
                case 2: position = afterFirstCancel
                default:
                    events.append(finish())
                    position = events.count
                }
                events.insert(["op": "connect"], at: position)
            }
            if random.chance(50), let first = events.firstIndex(where: { kind($0) == "connect" }) {
                events.insert(["op": "connect"], at: first + 1)
            }
            events += [["op": "disconnect"], send(a)]
            if random.chance(50) {
                events += [["op": "connect"], send(b)]
            }
        }
        if !events.contains(where: isUpstreamEnd) && random.chance(70) { events.append(finish()) }
        return ops + events
    }

    static func place(_ random: inout CombineFuzzRandom, in events: [Op]) -> Int {
        random.chance(50) ? events.count : random.between(0, events.count)
    }

    // ---- boundary cases ----

    static func name(_ op: Op) -> String {
        (op["name"] as? String) ?? ""
    }

    static func kind(_ op: Op) -> String {
        (op["op"] as? String) ?? ""
    }

    static func isEvent(_ op: Op) -> Bool {
        !["source", "demand", "subscriber", "operator"].contains(kind(op))
    }

    /// Where the events of a case begin: the setup and the operators come first.
    static func firstEvent(_ ops: [Op]) -> Int {
        ops.firstIndex(where: isEvent) ?? ops.count
    }

    static func operators(_ ops: [Op], among names: [String]) -> [Int] {
        ops.indices.filter { kind(ops[$0]) == "operator" && names.contains(name(ops[$0])) }
    }

    static func insertOperator(_ op: Op, into ops: inout [Op]) {
        ops.insert(op, at: firstEvent(ops))
    }

    static func count(_ op: Op) -> Int? {
        op["count"] as? Int
    }

    static func isUpstreamEnd(_ op: Op) -> Bool {
        ["finish", "fail"].contains(kind(op)) && op["to"] == nil
    }

    // ---- exclusion rules ----

    /// Operators that hand a request of the subscriber to the operator before them as it is.
    static let passing = ["map", "scale", "filter", "compactMap", "scan"]
    /// Operators that do so until the subscriber cancels, and take every request afterwards.
    static let passingUntilCancelled = ["tryMap", "prefix", "outputAt", "retry", "append", "prepend"]
    /// Operators whose subscription takes a request of zero.
    static let taking = ["buffer", "merge"]

    /// Operators that hand an element on to the operator after them as it arrives, changed or
    /// not, or drop it: none of them keeps elements back or makes one value of several (X13).
    static let handingOn = [
        "map", "scale", "filter", "compactMap", "tryMap", "removeDuplicates", "dropFirst", "dropWhile", "prefix", "prefixWhile",
        "scan", "replaceEmpty", "replaceError", "catch", "append", "prepend", "retry", "merge",
    ]

    /// Whether a request of zero made of the subscription of these operators over a subject ends
    /// the process (README.md, "A demand of zero").
    static func zeroEnds(_ operators: ArraySlice<Op>, cancelled: Bool) -> Bool {
        for op in operators.reversed() {
            let name = name(op)
            if taking.contains(name) || (cancelled && passingUntilCancelled.contains(name)) {
                return false
            }
            if !passing.contains(name) && !passingUntilCancelled.contains(name) {
                return true
            }
        }
        return true
    }

    /// Whether the buffer asks its upstream by request, which it does when the case does not say.
    static func asksByRequest(_ op: Op) -> Bool {
        name(op) == "buffer" && (op["prefetch"] as? String ?? "byRequest") == "byRequest"
    }

    /// Whether the subscriber's demand runs out: it asks for nothing when it is attached, or
    /// for a number of elements and for no more as it gets them.
    static func demandRunsOut(_ ops: [Op]) -> Bool {
        guard let demand = ops.first(where: { kind($0) == "demand" }), let initial = demand["initial"] as? Int else { return false }
        return initial == 0 || (demand["each"] as? Int ?? 0) == 0
    }

    /// Whether the operator is a flatMap without a count whose publishers have two values or more.
    static func holdsSeveral(_ op: Op) -> Bool {
        name(op) == "flatMap" && count(op) == nil && (op["values"] as? [Int] ?? []).count >= 2
    }

    /// X4 and X6 to X15.
    static func breaksRule(_ ops: [Op]) -> Bool {
        let chain = ops.filter { kind($0) == "operator" }
        if chain.contains(where: { op in
            guard name(op) == "outputIn" else { return false }
            let lower = op["lower"] as? Int ?? 0
            return lower < 0 || (count(op) ?? 3) < lower
        }) { return true }  // X18
        var attached = !ops.contains { kind($0) == "subscribe" }
        var cancelled = false
        var zero = false
        var counted = false
        var sentBeforeRequest = 0
        var requested = false
        var allAskedOfSeveral = false
        for op in ops {
            switch kind(op) {
            case "subscribe":
                attached = true
            case "cancel":
                cancelled = cancelled || attached
            case "send":
                if attached && !cancelled && !requested && op["to"] == nil {
                    sentBeforeRequest += 1
                }
            case "request":
                if attached && !cancelled && !requested {
                    requested = true
                    allAskedOfSeveral = count(op) == nil && sentBeforeRequest >= 2
                }
                guard let count = count(op) else { continue }
                if count == 0 {
                    zero = true
                    if attached && zeroEnds(chain[...], cancelled: cancelled) {
                        return true  // X6
                    }
                } else if attached && !cancelled {
                    counted = true
                }
            case "demand":
                counted = counted || (op["initial"] as? Int ?? 0) > 0
            default:
                break
            }
        }
        if zero && !operators(ops, among: ["flatMap", "catch", "tryCatch", "switchToLatest"]).isEmpty {
            return true  // X4
        }
        if chain.contains(where: { name($0) == "buffer" && count($0) == 0 && $0["whenFull"] as? String == "dropOldest" }) {
            return true  // X9
        }
        if ops.contains(where: { kind($0) == "demand" }), let replacing = chain.firstIndex(where: { name($0) == "replaceEmpty" }),
           chain[replacing...].contains(where: { ["replaceError", "catch", "tryCatch"].contains(name($0)) }) {
            return true  // X11
        }
        let source = ops.first(where: { kind($0) == "source" })?["kind"] as? String
        if source == "current",
           let throwing = chain.firstIndex(where: { name($0) == "tryMap" }),
           chain.indices.dropLast().contains(where: { $0 > throwing && asksByRequest(chain[$0]) }) {
            return true  // X12
        }
        if source == "current", let replacing = chain.firstIndex(where: { name($0) == "replaceEmpty" }),
           let replaced = chain[replacing...].firstIndex(where: { name($0) == "replaceError" }),
           chain[replaced...].contains(where: { name($0) == "zip" }) {
            return true  // X15
        }
        if allAskedOfSeveral, let flat = chain.first, holdsSeveral(flat),
           ops.first(where: { kind($0) == "demand" })?["initial"] as? Int == 0 {
            return true  // X14
        }
        if demandRunsOut(ops) {
            for (index, op) in chain.enumerated() where name(op) == "replaceEmpty" {
                let next = chain[(index + 1)...]
                let handed = next.prefix(while: { handingOn.contains(name($0)) })
                if (next.prefix(2) + handed).contains(where: { name($0) == "retry" }) {
                    return true  // X13
                }
                if let flat = next.first, holdsSeveral(flat) {
                    return true  // X14
                }
            }
        }
        for (index, op) in chain.enumerated() where count(op) == 0 && zeroEnds(chain[..<index], cancelled: false) {
            if name(op) == "flatMap" || (name(op) == "buffer" && op["prefetch"] as? String == "keepFull") {
                return true  // X8, X10
            }
            if name(op) == "collect" && (counted || chain[(index + 1)...].contains { !passing.contains(name($0)) }) {
                return true  // X7
            }
        }
        return false
    }

    // ---- mutations ----

    static func validBuffer(_ random: inout CombineFuzzRandom) -> Op {
        [
            "op": "operator", "name": "buffer", "count": random.between(1, 3),
            "prefetch": random.pick(["keepFull", "byRequest"]), "whenFull": random.pick(["dropNewest", "dropOldest"]),
        ]
    }

    /// Where a request of zero can stand in the case without breaking a rule.
    static func placesOfRequestOfZero(_ ops: [Op]) -> [Int] {
        (firstEvent(ops)...ops.count).filter { place in
            var with = ops
            with.insert(["op": "request", "count": 0], at: place)
            return !breaksRule(with)
        }
    }

    /// Puts one thing into the case that no valid case holds. The kind the seed chooses is tried
    /// first, then the kinds after it, until one applies and breaks no exclusion rule; a huge
    /// value (kind 1) always does.
    static func mutate(_ ops: inout [Op], _ random: inout CombineFuzzRandom) {
        let first = random.below(8)
        for step in 0..<8 {
            var changed = ops
            if apply((first + step) % 8, to: &changed, &random) && !breaksRule(changed) {
                ops = changed
                return
            }
        }
        fatalError("NashiFuzz: no mutation applies to a case")
    }

    /// False when the mutation has nothing to put in.
    static func apply(_ mutation: Int, to ops: inout [Op], _ random: inout CombineFuzzRandom) -> Bool {
        switch mutation {
        case 0:  // a count of zero, and before the operator a buffer where a rule asks for one (X7, X8, X10)
            let found = operators(ops, among: zeroCounted)
            var index: Int
            if found.isEmpty {
                index = firstEvent(ops)
                var op: Op = ["op": "operator", "name": random.pick(zeroCounted), "count": 0]
                if name(op) == "flatMap" {
                    op["values"] = values(&random)
                } else if name(op) == "buffer" {
                    op["prefetch"] = random.pick(["keepFull", "byRequest"])
                    op["whenFull"] = "dropNewest"  // X9
                }
                ops.insert(op, at: index)
            } else {
                index = random.pick(found)
                ops[index]["count"] = 0
            }
            if breaksRule(ops) && ["collect", "flatMap", "buffer"].contains(name(ops[index])) {
                ops.insert(validBuffer(&random), at: index)
            }
        case 1:  // a huge value, sent or as an operand
            let sends = ops.indices.filter { kind(ops[$0]) == "send" }
            if sends.isEmpty || random.chance(30) {
                insertOperator(["op": "operator", "name": random.pick(["map", "scale", "reduce", "scan"]), "k": random.pick(huge)], into: &ops)
            } else {
                ops[random.pick(sends)]["value"] = random.pick(huge)
            }
        case 2:  // a huge count (X3 bounds outputAt)
            let found = operators(ops, among: hugeCounted)
            if found.isEmpty {
                insertOperator(["op": "operator", "name": random.pick(["prefix", "dropFirst"]), "count": Int.max], into: &ops)
            } else {
                let index = random.pick(found)
                ops[index]["count"] = name(ops[index]) == "outputAt" ? 1 << 62 : Int.max
            }
        case 3:  // an empty array
            let found = operators(ops, among: listed)
            if found.isEmpty {
                insertOperator(["op": "operator", "name": random.pick(["append", "prepend"]), "values": [Int]()], into: &ops)
            } else {
                ops[random.pick(found)]["values"] = [Int]()
            }
        case 4:  // no demand at first, and sometimes a request later
            ops.removeAll { kind($0) == "demand" }
            ops.insert(["op": "demand", "initial": 0, "each": random.between(0, 1)], at: 0)
            if random.chance(50) {
                ops.insert(["op": "request", "count": random.between(1, 2)], at: random.between(firstEvent(ops), ops.count))
            }
        case 5:  // a second end of the upstream, or a second cancel, after the first
            let end: Op
            let isSame: (Op) -> Bool
            switch random.below(3) {
            case 0: (end, isSame) = (["op": "finish"], isUpstreamEnd)
            case 1: (end, isSame) = (["op": "fail", "code": random.between(7, 9)], isUpstreamEnd)
            default: (end, isSame) = (["op": "cancel"], { kind($0) == "cancel" })
            }
            if !ops.contains(where: isSame) {
                ops.insert(end, at: random.between(firstEvent(ops), ops.count))
            }
            let earliest = ops.firstIndex(where: isSame) ?? ops.count - 1
            ops.insert(end, at: random.between(earliest + 1, ops.count))
        case 6:  // events before the subscriber is attached, and sometimes a second attachment asked for
            for _ in 0..<(random.chance(40) ? 2 : 1) {
                ops.insert(["op": "subscribe"], at: random.between(firstEvent(ops), ops.count))
            }
        default:  // a request of zero where a subscription takes it (X4, X6)
            guard operators(ops, among: ["flatMap", "catch", "tryCatch", "switchToLatest"]).isEmpty else { return false }
            var places = placesOfRequestOfZero(ops)
            if places.isEmpty {
                let chain = ops.filter { kind($0) == "operator" }
                if !zeroEnds(chain[...], cancelled: true) && !ops.contains(where: { kind($0) == "cancel" }) && random.chance(50) {
                    ops.insert(["op": "cancel"], at: random.between(firstEvent(ops), ops.count))
                } else {
                    insertOperator(validBuffer(&random), into: &ops)
                }
                places = placesOfRequestOfZero(ops)
            }
            guard !places.isEmpty else { return false }
            ops.insert(["op": "request", "count": 0], at: random.pick(places))
        }
        return true
    }
}
