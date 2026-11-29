// SPDX-License-Identifier: Apache-2.0
// The generator of the Combine fuzzer (PROMPT.md §7.7). It runs on Linux only, as a function of
// the probe stage: it reads {"fuzz": 1, "module": "Combine", "generate": {"start", "count"}} from
// the file NASHI_PROBE_INPUT names and records one case for each seed start ..< start + count.
// A case depends on its seed alone, so any range gives a seed the same case. One seed in five
// (seed mod 5 == 4) gives a boundary case, the others a valid one.
// fuzz/Combine/README.md states the operations and what "valid" and "boundary" hold.
//
// Exclusion rules. An input that ends the simulator's process is not generated (§7.7); each rule
// names where the precondition is recorded.
//   X1  no demand below zero, as an initial demand, a returned demand, or a request
//       (docs/spec/Combine/Protocols.md: `Subscribers.Demand.max(_:)` with a negative count).
//   X2  no count below zero for prefix, dropFirst, outputAt, collect, or buffer
//       (docs/spec/Combine/SequenceOperators.md, "Ended the process"; Reducing.md and
//       Buffering.md, a limited request with a negative count).
//   X3  no index of outputAt above the greatest Int less two (SequenceOperators.md).
//   X4  no request of zero through a chain that holds flatMap or catch
//       (docs/spec/Combine/Flattening.md F27, ErrorHandling.md C19).
//   X5  no count of retry below zero: such a retry never runs out (ErrorHandling.md), and a
//       subject that has failed fails every new subscriber, so the case would not end.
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
        if boundary {
            // The first mutation always applies; a second one sometimes joins it.
            mutate(&ops, &random)
            if random.chance(40) {
                mutate(&ops, &random)
            }
        }
        return ["id": "s\(seed)", "seed": seed, "class": boundary ? "boundary" : "valid", "ops": ops]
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
        var ops: [Op] = []
        if random.chance(15) {
            ops.append(["op": "source", "kind": "current", "value": random.between(-3, 9)])
        }
        if random.chance(40) {
            var demand: Op = ["op": "demand", "each": random.between(0, 2)]
            if random.chance(70) {
                demand["initial"] = random.between(1, 4)
            }
            ops.append(demand)
        }
        var sides = 0
        for _ in 0..<random.between(0, 4) {
            ops.append(validOperator(&random, side: &sides))
        }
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
            ops.append(event)
        }
        // A valid case ends at most once, and nothing follows its end.
        if random.chance(70) {
            ops.append(random.chance(75) ? ["op": "finish"] : ["op": "fail", "code": random.between(1, 3)])
        } else if random.chance(15) {
            ops.append(["op": "cancel"])
        }
        return ops
    }

    // ---- boundary cases ----

    static func name(_ op: Op) -> String {
        (op["name"] as? String) ?? ""
    }

    static func kind(_ op: Op) -> String {
        (op["op"] as? String) ?? ""
    }

    static func isEvent(_ op: Op) -> Bool {
        !["source", "demand", "operator"].contains(kind(op))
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

    /// X4: a request of zero is not sent through flatMap or catch.
    static func takesRequestOfZero(_ ops: [Op]) -> Bool {
        operators(ops, among: ["flatMap", "catch"]).isEmpty
    }

    static func mutate(_ ops: inout [Op], _ random: inout CombineFuzzRandom) {
        switch random.below(8) {
        case 0:  // a count of zero
            let found = operators(ops, among: zeroCounted)
            if found.isEmpty {
                insertOperator(["op": "operator", "name": random.pick(["prefix", "dropFirst", "collect"]), "count": 0], into: &ops)
            } else {
                ops[random.pick(found)]["count"] = 0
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
        case 5:  // events after the end
            if !ops.contains(where: { ["finish", "fail"].contains(kind($0)) && $0["to"] == nil }) {
                ops.append(random.chance(50) ? ["op": "finish"] : ["op": "fail", "code": 7])
            }
            for _ in 0..<random.between(1, 3) {
                switch random.below(4) {
                case 0: ops.append(["op": "send", "value": random.between(-5, 20)])
                case 1: ops.append(["op": "finish"])
                case 2: ops.append(["op": "fail", "code": 9])
                default: ops.append(["op": "request", "count": 1])
                }
            }
        case 6:  // events before the subscriber is attached, or a second attachment asked for
            if !ops.contains(where: { kind($0) == "subscribe" }) {
                ops.insert(["op": "subscribe"], at: random.between(firstEvent(ops), ops.count))
            }
        default:  // a request of zero (X4), or a cancel with an event after it
            let at = random.between(firstEvent(ops), ops.count)
            if random.chance(50) && takesRequestOfZero(ops) {
                ops.insert(["op": "request", "count": 0], at: at)
            } else {
                ops.insert(["op": "cancel"], at: at)
                switch random.below(3) {
                case 0: ops.append(["op": "cancel"])
                case 1: ops.append(["op": "request", "count": 1])
                default: ops.append(["op": "send", "value": random.between(-5, 20)])
                }
            }
        }
    }
}
