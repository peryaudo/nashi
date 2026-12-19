// SPDX-License-Identifier: Apache-2.0
// The interpreter of the Combine fuzzer (PROMPT.md §7.7): a probe built on both sides. It reads a
// batch of cases from the file the environment variable NASHI_PROBE_INPUT names, builds each
// case's operator chain, plays its events, and records the log of what the subscriber received.
// fuzz/Combine/README.md states the operations; fuzz/minimize/README.md the batch and the records.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Fuzz_Interpreter(_ r: Recorder) {
    let batch = CombineFuzzInterpreter.batch()
    r.record("fuzz", ["format": 1, "module": "Combine", "cases": batch.cases.count])
    for item in batch.cases {
        // On standard error before the case runs: the last such line of a host that ended names
        // the case that ended it.
        FileHandle.standardError.write(Data("NashiFuzz: case \(item.id)\n".utf8))
        r.record("case " + item.id, CombineFuzzInterpreter.run(item))
    }
}

private struct CombineFuzzFailure: Error, CustomStringConvertible {
    let code: Int
    var description: String { "error \(code)" }
}

private struct CombineFuzzOtherFailure: Error {
    let code: Int
}

private final class CombineFuzzPrintStream: TextOutputStream {
    let record: (String) -> Void
    private var pending = ""

    init(record: @escaping (String) -> Void) { self.record = record }

    func write(_ string: String) {
        pending += string
        while let newline = pending.firstIndex(of: "\n") {
            record(String(pending[..<newline]))
            pending.removeSubrange(...newline)
        }
    }
}

private struct CombineFuzzEncoder: TopLevelEncoder {
    let throwOn: String?
    let code: Int

    func encode<T: Encodable>(_ value: T) throws -> Data {
        if let throwOn, (value as? String) == throwOn { throw CombineFuzzOtherFailure(code: code) }
        return try JSONEncoder().encode(value)
    }
}

private struct CombineFuzzDecoder: TopLevelDecoder {
    func decode<T: Decodable>(_ type: T.Type, from input: Data) throws -> T {
        try JSONDecoder().decode(type, from: input)
    }
}

// A single-threaded clock shared by every operator in a case. Scheduling only
// enqueues work, including work due now. Equal deadlines run in insertion order.
private final class CombineFuzzClock: Scheduler {
    struct Stride: SignedNumeric, Comparable, SchedulerTimeIntervalConvertible {
        var ticks: Int
        init(_ ticks: Int) { self.ticks = ticks }
        init(integerLiteral value: Int) { self.init(value) }
        init?<T: BinaryInteger>(exactly source: T) {
            guard let ticks = Int(exactly: source) else { return nil }
            self.init(ticks)
        }
        var magnitude: UInt { ticks.magnitude }
        static func < (lhs: Self, rhs: Self) -> Bool { lhs.ticks < rhs.ticks }
        static func + (lhs: Self, rhs: Self) -> Self { Self(lhs.ticks + rhs.ticks) }
        static func - (lhs: Self, rhs: Self) -> Self { Self(lhs.ticks - rhs.ticks) }
        static func * (lhs: Self, rhs: Self) -> Self { Self(lhs.ticks * rhs.ticks) }
        static func *= (lhs: inout Self, rhs: Self) { lhs = lhs * rhs }
        static func seconds(_ s: Int) -> Self { Self(s * 1000) }
        static func seconds(_ s: Double) -> Self { Self(Int(s * 1000)) }
        static func milliseconds(_ ms: Int) -> Self { Self(ms) }
        static func microseconds(_ us: Int) -> Self { Self(us / 1000) }
        static func nanoseconds(_ ns: Int) -> Self { Self(ns / 1_000_000) }
    }

    struct Time: Strideable {
        var ticks: Int
        func distance(to other: Time) -> Stride { Stride(other.ticks - ticks) }
        func advanced(by stride: Stride) -> Time { Time(ticks: ticks + stride.ticks) }
    }

    private final class Ticket: Cancellable {
        var cancelled = false
        func cancel() { cancelled = true }
    }

    private struct Work {
        var date: Int
        let interval: Int?
        let ticket: Ticket
        let action: () -> Void
    }

    typealias SchedulerOptions = Never
    private(set) var now = Time(ticks: 0)
    var minimumTolerance: Stride { 0 }
    private var pending: [Work] = []

    func schedule(options: Never?, _ action: @escaping () -> Void) {
        schedule(after: now, tolerance: 0, options: options, action)
    }

    func schedule(after date: Time, tolerance: Stride, options: Never?, _ action: @escaping () -> Void) {
        pending.append(Work(date: date.ticks, interval: nil, ticket: Ticket(), action: action))
    }

    func schedule(after date: Time, interval: Stride, tolerance: Stride, options: Never?, _ action: @escaping () -> Void) -> any Cancellable {
        guard interval.ticks > 0 else { CombineFuzzInterpreter.unusable("nonpositive repeating interval") }
        let ticket = Ticket()
        pending.append(Work(date: date.ticks, interval: interval.ticks, ticket: ticket, action: action))
        return ticket
    }

    func advance(_ ticks: Int) {
        guard (0...1000).contains(ticks), now.ticks <= Int.max - ticks else {
            CombineFuzzInterpreter.unusable("time advance outside 0...1000")
        }
        let end = now.ticks + ticks
        while let index = pending.indices.min(by: { pending[$0].date < pending[$1].date }),
              pending[index].date <= end {
            var work = pending.remove(at: index)
            if work.ticket.cancelled { continue }
            now = Time(ticks: max(now.ticks, work.date))
            work.action()
            if let interval = work.interval, !work.ticket.cancelled {
                work.date = now.ticks + interval
                pending.append(work)
            }
        }
        now = Time(ticks: end)
    }

    func discard() { pending.removeAll() }
}

private struct CombineFuzzOp: Decodable {
    var op: String
    var name: String?
    var kind: String?
    var value: Int?
    var text: String?
    var k: Int?
    var pred: String?
    var code: Int?
    var count: Int?
    var lower: Int?
    var throwOn: Int?
    var values: [Int]?
    var initial: Int?
    var each: Int?
    var side: Int?
    var sides: [Int]?
    var subscriber: Int?
    var connection: Int?
    var to: Int?
    var prefetch: String?
    var whenFull: String?
    var completeImmediately: Bool?
    var ticks: Int?
    var latest: Bool?
}

private struct CombineFuzzCase: Decodable {
    var id: String
    var ops: [CombineFuzzOp]
}

private struct CombineFuzzBatch: Decodable {
    var fuzz: Int
    var module: String
    var cases: [CombineFuzzCase]
}

private final class CombineFuzzSubscriber: Subscriber {
    typealias Input = Int
    typealias Failure = CombineFuzzFailure

    var log: [String] = []
    var subscription: (any Subscription)?
    let initial: Subscribers.Demand?
    let each: Subscribers.Demand

    init(initial: Subscribers.Demand?, each: Subscribers.Demand) {
        self.initial = initial
        self.each = each
    }

    func receive(subscription: any Subscription) {
        log.append("subscription")
        self.subscription = subscription
        if let initial {
            subscription.request(initial)
        }
    }

    func receive(_ input: Int) -> Subscribers.Demand {
        log.append("value \(input)")
        return each
    }

    func receive(completion: Subscribers.Completion<CombineFuzzFailure>) {
        switch completion {
        case .finished: log.append("finished")
        case .failure(let failure): log.append("failure \(failure.code)")
        }
    }
}

private final class CombineFuzzObject: ObservableObject {
    @Published var value: Int

    init(_ value: Int) { self.value = value }
}

private final class CombineFuzzTarget {
    let record: (Int) -> Void
    var value = 0 { didSet { record(value) } }

    init(record: @escaping (Int) -> Void) { self.record = record }
}

private enum CombineFuzzInterpreter {
    typealias Stream = AnyPublisher<Int, CombineFuzzFailure>
    typealias Side = PassthroughSubject<Int, CombineFuzzFailure>

    /// An input the interpreter cannot run is a failure of the fuzzer, not a result of a case.
    static func unusable(_ message: String) -> Never {
        fatalError("NashiFuzz: unusable input: \(message)")
    }

    static func batch() -> CombineFuzzBatch {
        guard let path = ProcessInfo.processInfo.environment["NASHI_PROBE_INPUT"] else {
            unusable("NASHI_PROBE_INPUT is not set")
        }
        guard let data = FileManager.default.contents(atPath: path) else {
            unusable("the file NASHI_PROBE_INPUT names cannot be read")
        }
        let batch: CombineFuzzBatch
        do {
            batch = try JSONDecoder().decode(CombineFuzzBatch.self, from: data)
        } catch {
            unusable("the batch cannot be decoded: \(error)")
        }
        guard batch.fuzz == 1, batch.module == "Combine" else {
            unusable("the batch is not of format 1 for the module Combine")
        }
        return batch
    }

    /// A count that is absent asks for everything.
    static func demand(_ count: Int?) -> Subscribers.Demand {
        guard let count else { return .unlimited }
        return .max(count)
    }

    static func predicate(_ op: CombineFuzzOp) -> (Int) -> Bool {
        let k = op.k ?? 0
        switch op.pred ?? "always" {
        case "lt": return { $0 < k }
        case "even": return { $0 & 1 == 0 }
        case "always": return { _ in true }
        case "never": return { _ in false }
        default: unusable("the predicate \(op.pred ?? "")")
        }
    }

    static func shifted(_ values: [Int], by amount: Int) -> Stream {
        values.map { $0 &+ amount }.publisher.setFailureType(to: CombineFuzzFailure.self).eraseToAnyPublisher()
    }

    static func recovered(_ value: Int) -> Stream {
        Just(value).setFailureType(to: CombineFuzzFailure.self).eraseToAnyPublisher()
    }

    static func sum(_ values: [Int]) -> Int {
        var total = 0
        for value in values {
            total = total &+ value
        }
        return total
    }

    static func apply(_ op: CombineFuzzOp, to up: Stream, clock: CombineFuzzClock, sides: inout [Int: Side], connections: inout [Int: () -> any Cancellable], record: @escaping (String) -> Void) -> Stream {
        let k = op.k ?? 0
        let test = predicate(op)
        func side(_ number: Int) -> Side {
            let subject = Side()
            if sides[number] == nil {
                sides[number] = subject
            }
            return subject
        }
        let number = op.side ?? 1
        let sideNumbers = op.sides ?? [number]
        func connectable<P: ConnectablePublisher>(_ publisher: P) -> Stream
            where P.Output == Int, P.Failure == CombineFuzzFailure {
            connections[op.connection ?? 1] = { publisher.connect() }
            return publisher.eraseToAnyPublisher()
        }
        func checked(_ value: Int) throws {
            if value == op.throwOn { throw CombineFuzzOtherFailure(code: op.code ?? 0) }
        }
        func throwingTest(_ value: Int) throws -> Bool {
            try checked(value)
            return test(value)
        }
        func normalize<P: Publisher>(_ publisher: P) -> Stream where P.Output == Int, P.Failure == any Error {
            publisher.mapError { error in
                if let failure = error as? CombineFuzzFailure { return failure }
                if let failure = error as? CombineFuzzOtherFailure { return CombineFuzzFailure(code: failure.code) }
                return CombineFuzzFailure(code: -1)
            }.eraseToAnyPublisher()
        }
        switch op.name ?? "" {
        case "delay", "debounce", "throttle", "timeout", "collectByTime", "collectByTimeOrCount":
            let ticks = op.ticks ?? 1
            guard (1...1000).contains(ticks) else { unusable("time interval outside 1...1000") }
            let interval = CombineFuzzClock.Stride(ticks)
            switch op.name {
            case "delay": return up.delay(for: interval, scheduler: clock).eraseToAnyPublisher()
            case "debounce": return up.debounce(for: interval, scheduler: clock).eraseToAnyPublisher()
            case "collectByTime":
                return up.collect(.byTime(clock, interval)).map { sum($0) }.eraseToAnyPublisher()
            case "collectByTimeOrCount":
                return up.collect(.byTimeOrCount(clock, interval, op.count ?? 1)).map { sum($0) }.eraseToAnyPublisher()
            case "throttle": return up.throttle(for: interval, scheduler: clock, latest: op.latest ?? true).eraseToAnyPublisher()
            default:
                let error: (() -> CombineFuzzFailure)? = op.code.map { code in { CombineFuzzFailure(code: code) } }
                return up.timeout(interval, scheduler: clock, customError: error).eraseToAnyPublisher()
            }
        case "receiveOn": return up.receive(on: clock).eraseToAnyPublisher()
        case "subscribeOn": return up.subscribe(on: clock).eraseToAnyPublisher()
        case "measureInterval": return up.measureInterval(using: clock).map { $0.ticks }.eraseToAnyPublisher()
        case "stringMap":
            return up.map { String($0) }.map { $0.count }.eraseToAnyPublisher()
        case "mapError":
            return up.mapError { CombineFuzzOtherFailure(code: $0.code &+ k) }
                .mapError { CombineFuzzFailure(code: $0.code) }.eraseToAnyPublisher()
        case "setFailureType":
            return up.replaceError(with: k).setFailureType(to: CombineFuzzOtherFailure.self)
                .mapError { CombineFuzzFailure(code: $0.code) }.eraseToAnyPublisher()
        case "tryCatch":
            return normalize(up.tryCatch { failure -> Stream in
                try checked(failure.code)
                return recovered(failure.code &+ k)
            })
        case "replaceNil":
            return up.map { test($0) ? Optional<Int>.none : $0 }.replaceNil(with: k).eraseToAnyPublisher()
        case "ignoreOutput":
            return up.ignoreOutput().map { (value: Never) -> Int in switch value {} }.eraseToAnyPublisher()
        case "removeDuplicatesBy":
            return up.removeDuplicates(by: { test($0) == test($1) }).eraseToAnyPublisher()
        case "tryRemoveDuplicates":
            return normalize(up.tryRemoveDuplicates { previous, value in
                try checked(value)
                return test(previous) == test(value)
            })
        case "tryFilter": return normalize(up.tryFilter(throwingTest))
        case "tryCompactMap": return normalize(up.tryCompactMap { try throwingTest($0) ? $0 : nil })
        case "tryDropWhile": return normalize(up.tryDrop(while: throwingTest))
        case "tryPrefixWhile": return normalize(up.tryPrefix(while: throwingTest))
        case "tryFirstWhere": return normalize(up.tryFirst(where: throwingTest))
        case "tryLastWhere": return normalize(up.tryLast(where: throwingTest))
        case "tryAllSatisfy": return normalize(up.tryAllSatisfy(throwingTest).map { $0 ? 1 : 0 })
        case "tryContains": return normalize(up.tryContains(where: throwingTest).map { $0 ? 1 : 0 })
        case "tryMin", "tryMax":
            func compare(_ a: Int, _ b: Int) throws -> Bool {
                try checked(a)
                try checked(b)
                return a < b
            }
            if op.name == "tryMin" { return normalize(up.tryMin(by: compare)) }
            return normalize(up.tryMax(by: compare))
        case "tryReduce":
            return normalize(up.tryReduce(k) { total, value in
                try checked(value)
                return total &+ value
            })
        case "tryScan":
            return normalize(up.tryScan(k) { total, value in
                try checked(value)
                return total &+ value
            })
        case "outputIn":
            let lower = op.lower ?? 0
            let upper = op.count ?? 3
            guard lower >= 0, upper >= lower else { unusable("the output range") }
            return up.output(in: lower..<upper).eraseToAnyPublisher()
        case "encode":
            let encoder = CombineFuzzEncoder(throwOn: op.throwOn.map { String($0) }, code: op.code ?? 0)
            return normalize(up.map { String($0) }.encode(encoder: encoder).map { $0.count })
        case "decode":
            return normalize(up.map { value in
                Data((test(value) ? "invalid" : String(value)).utf8)
            }.decode(type: Int.self, decoder: CombineFuzzDecoder()))
        case "handleEvents":
            return up.handleEvents(receiveSubscription: { _ in record("handle subscription") },
                receiveOutput: { record("handle value \($0)") },
                receiveCompletion: { completion in
                    switch completion {
                    case .finished: record("handle finished")
                    case .failure(let error): record("handle failure \(error.code)")
                    }
                }, receiveCancel: { record("handle cancel") },
                receiveRequest: { record("handle request \($0)") }).eraseToAnyPublisher()
        case "print":
            return up.print("P", to: CombineFuzzPrintStream { record("print " + $0) }).eraseToAnyPublisher()
        case "map":
            return up.map { $0 &+ k }.eraseToAnyPublisher()
        case "scale":
            return up.map { $0 &* k }.eraseToAnyPublisher()
        case "filter":
            return up.filter(test).eraseToAnyPublisher()
        case "compactMap":
            return up.compactMap { test($0) ? $0 : nil }.eraseToAnyPublisher()
        case "tryMap":
            let code = op.code ?? 0
            return up.tryMap { value -> Int in
                if test(value) {
                    throw CombineFuzzFailure(code: code)
                }
                return value
            }
            .mapError { ($0 as? CombineFuzzFailure) ?? CombineFuzzFailure(code: -1) }
            .eraseToAnyPublisher()
        case "removeDuplicates":
            return up.removeDuplicates().eraseToAnyPublisher()
        case "dropFirst":
            return up.dropFirst(op.count ?? 1).eraseToAnyPublisher()
        case "dropWhile":
            return up.drop(while: test).eraseToAnyPublisher()
        case "prefix":
            return up.prefix(op.count ?? 1).eraseToAnyPublisher()
        case "prefixWhile":
            return up.prefix(while: test).eraseToAnyPublisher()
        case "first":
            return up.first().eraseToAnyPublisher()
        case "firstWhere":
            return up.first(where: test).eraseToAnyPublisher()
        case "last":
            return up.last().eraseToAnyPublisher()
        case "lastWhere":
            return up.last(where: test).eraseToAnyPublisher()
        case "outputAt":
            return up.output(at: op.count ?? 0).eraseToAnyPublisher()
        case "count":
            return up.count().eraseToAnyPublisher()
        case "min":
            return up.min().eraseToAnyPublisher()
        case "max":
            return up.max().eraseToAnyPublisher()
        case "reduce":
            return up.reduce(k) { $0 &+ $1 }.eraseToAnyPublisher()
        case "scan":
            return up.scan(k) { $0 &+ $1 }.eraseToAnyPublisher()
        case "replaceEmpty":
            return up.replaceEmpty(with: k).eraseToAnyPublisher()
        case "replaceError":
            return up.replaceError(with: k).setFailureType(to: CombineFuzzFailure.self).eraseToAnyPublisher()
        case "catch":
            return up.catch { failure in recovered(failure.code &+ k) }.eraseToAnyPublisher()
        case "append":
            return up.append(op.values ?? []).eraseToAnyPublisher()
        case "prepend":
            return up.prepend(op.values ?? []).eraseToAnyPublisher()
        case "collect":
            if let count = op.count {
                return up.collect(count).map { sum($0) }.eraseToAnyPublisher()
            }
            return up.collect().map { sum($0) }.eraseToAnyPublisher()
        case "flatMap":
            let values = op.values ?? []
            return up.flatMap(maxPublishers: demand(op.count)) { value in shifted(values, by: value) }.eraseToAnyPublisher()
        case "buffer":
            let prefetch: Publishers.PrefetchStrategy
            switch op.prefetch ?? "byRequest" {
            case "keepFull": prefetch = .keepFull
            case "byRequest": prefetch = .byRequest
            default: unusable("the prefetch \(op.prefetch ?? "")")
            }
            switch op.whenFull ?? "dropNewest" {
            case "dropNewest":
                return up.buffer(size: op.count ?? 1, prefetch: prefetch, whenFull: .dropNewest).eraseToAnyPublisher()
            case "dropOldest":
                return up.buffer(size: op.count ?? 1, prefetch: prefetch, whenFull: .dropOldest).eraseToAnyPublisher()
            default:
                unusable("the whenFull \(op.whenFull ?? "")")
            }
        case "retry":
            return up.retry(op.count ?? 0).eraseToAnyPublisher()
        case "allSatisfy":
            return up.allSatisfy(test).map { $0 ? 1 : 0 }.eraseToAnyPublisher()
        case "contains":
            return up.contains(k).map { $0 ? 1 : 0 }.eraseToAnyPublisher()
        case "share":
            return up.share().eraseToAnyPublisher()
        case "multicast":
            return connectable(up.multicast(subject: Side()))
        case "makeConnectable":
            let publisher = up.replaceError(with: 0).makeConnectable()
            connections[op.connection ?? 1] = { publisher.connect() }
            return publisher.setFailureType(to: CombineFuzzFailure.self).eraseToAnyPublisher()
        case "autoconnect":
            return up.multicast(subject: Side()).autoconnect().eraseToAnyPublisher()
        case "appendPublisher":
            return up.append(side(number)).eraseToAnyPublisher()
        case "prependPublisher":
            return up.prepend(side(number)).eraseToAnyPublisher()
        case "dropUntilOutput":
            return up.drop(untilOutputFrom: side(number)).eraseToAnyPublisher()
        case "prefixUntilOutput":
            return up.prefix(untilOutputFrom: side(number)).eraseToAnyPublisher()
        case "switchToLatest":
            var inner: [Int: Side] = [:]
            for number in sideNumbers { inner[number] = side(number) }
            return up.map { inner[$0]?.eraseToAnyPublisher() ?? Empty<Int, CombineFuzzFailure>().eraseToAnyPublisher() }
                .switchToLatest().eraseToAnyPublisher()
        case "merge", "zip", "combineLatest":
            let others = sideNumbers.map { side($0) }
            switch (op.name, others.count) {
            case ("merge", 1): return up.merge(with: others[0]).eraseToAnyPublisher()
            case ("merge", 2): return up.merge(with: others[0], others[1]).eraseToAnyPublisher()
            case ("merge", 3): return up.merge(with: others[0], others[1], others[2]).eraseToAnyPublisher()
            case ("merge", 4): return up.merge(with: others[0], others[1], others[2], others[3]).eraseToAnyPublisher()
            case ("merge", 5): return up.merge(with: others[0], others[1], others[2], others[3], others[4]).eraseToAnyPublisher()
            case ("merge", 6): return up.merge(with: others[0], others[1], others[2], others[3], others[4], others[5]).eraseToAnyPublisher()
            case ("merge", 7): return up.merge(with: others[0], others[1], others[2], others[3], others[4], others[5], others[6]).eraseToAnyPublisher()
            case ("merge", _):
                return Publishers.MergeMany([up] + others.map { $0.eraseToAnyPublisher() }).eraseToAnyPublisher()
            case ("zip", 1): return up.zip(others[0]).map { $0.0 &+ $0.1 }.eraseToAnyPublisher()
            case ("zip", 2): return up.zip(others[0], others[1]).map { $0.0 &+ $0.1 &+ $0.2 }.eraseToAnyPublisher()
            case ("zip", 3): return up.zip(others[0], others[1], others[2]).map { $0.0 &+ $0.1 &+ $0.2 &+ $0.3 }.eraseToAnyPublisher()
            case ("combineLatest", 1): return up.combineLatest(others[0]).map { $0.0 &+ $0.1 }.eraseToAnyPublisher()
            case ("combineLatest", 2): return up.combineLatest(others[0], others[1]).map { $0.0 &+ $0.1 &+ $0.2 }.eraseToAnyPublisher()
            case ("combineLatest", 3): return up.combineLatest(others[0], others[1], others[2]).map { $0.0 &+ $0.1 &+ $0.2 &+ $0.3 }.eraseToAnyPublisher()
            default: unusable("the combining operator arity")
            }
        default:
            unusable("the operator \(op.name ?? "")")
        }
    }

    /// Plays one case and returns the log: a line `> <op>` before each event of the case, and
    /// between them what the subscriber received.
    static func run(_ item: CombineFuzzCase) -> [String] {
        let source = item.ops.first { $0.op == "source" }
        let demands = item.ops.first { $0.op == "demand" && ($0.subscriber ?? 0) == 0 }
        // An initial demand of 0 requests nothing; an absent one requests everything.
        let initial: Subscribers.Demand?
        if let demands, let count = demands.initial {
            initial = count == 0 ? nil : .max(count)
        } else {
            initial = .unlimited
        }
        let subscriber = CombineFuzzSubscriber(initial: initial, each: .max(demands?.each ?? 0))
        let passthrough = PassthroughSubject<Int, CombineFuzzFailure>()
        let text = PassthroughSubject<String, CombineFuzzOtherFailure>()
        let current = CurrentValueSubject<Int, CombineFuzzFailure>(source?.value ?? 0)
        let kind = source?.kind ?? "passthrough"
        let object = CombineFuzzObject(source?.value ?? 0)
        let assigned = PassthroughSubject<Int, Never>()
        var promise: Future<Int, CombineFuzzFailure>.Promise?
        var factoryCalls = 0
        let streamSource: Stream
        switch kind {
        case "passthrough": streamSource = passthrough.eraseToAnyPublisher()
        case "text":
            streamSource = text.map { $0.count }.mapError { CombineFuzzFailure(code: $0.code) }.eraseToAnyPublisher()
        case "current": streamSource = current.eraseToAnyPublisher()
        case "published", "assignPublished":
            streamSource = object.$value.setFailureType(to: CombineFuzzFailure.self).eraseToAnyPublisher()
            if kind == "assignPublished" { assigned.assign(to: &object.$value) }
        case "future":
            streamSource = Future<Int, CombineFuzzFailure> { resolve in
                promise = resolve
                if let value = source?.value { resolve(.success(value)) }
                else if let code = source?.code { resolve(.failure(CombineFuzzFailure(code: code))) }
            }.eraseToAnyPublisher()
        case "deferred":
            streamSource = Deferred {
                factoryCalls += 1
                subscriber.log.append("factory")
                return (source?.values ?? []).publisher.setFailureType(to: CombineFuzzFailure.self)
            }.eraseToAnyPublisher()
        case "just": streamSource = recovered(source?.value ?? 0)
        case "empty":
            streamSource = Empty<Int, CombineFuzzFailure>(completeImmediately: source?.completeImmediately ?? true).eraseToAnyPublisher()
        case "fail":
            streamSource = Fail<Int, CombineFuzzFailure>(error: CombineFuzzFailure(code: source?.code ?? 0)).eraseToAnyPublisher()
        case "record":
            let completion: Subscribers.Completion<CombineFuzzFailure> = source?.code.map { .failure(CombineFuzzFailure(code: $0)) } ?? .finished
            streamSource = Record(output: source?.values ?? [], completion: completion).eraseToAnyPublisher()
        case "sequence": streamSource = shifted(source?.values ?? [], by: 0)
        default: unusable("the source \(kind)")
        }
        let clock = CombineFuzzClock()
        defer { clock.discard() }
        var stream = streamSource
        var sides: [Int: Side] = [:]
        var connections: [Int: () -> any Cancellable] = [:]
        var connected: [Int: [any Cancellable]] = [:]
        for op in item.ops where op.op == "operator" {
            stream = apply(op, to: stream, clock: clock, sides: &sides, connections: &connections, record: { subscriber.log.append($0) })
        }
        var subscribers = [0: subscriber]
        for setup in item.ops where setup.op == "subscriber" && setup.subscriber != nil {
            let id = setup.subscriber ?? 0
            guard id > 0, subscribers[id] == nil, setup.kind == nil || setup.kind == "recording" else {
                unusable("the numbered subscriber")
            }
            let config = item.ops.first { $0.op == "demand" && $0.subscriber == id }
            let count = config?.initial
            subscribers[id] = CombineFuzzSubscriber(initial: count == 0 ? nil : demand(count), each: .max(config?.each ?? 0))
        }
        let ids = subscribers.keys.sorted()
        var attachedIDs = Set<Int>()
        func attachNumbered(_ id: Int) {
            if let target = subscribers[id], attachedIDs.insert(id).inserted { stream.subscribe(target) }
        }

        let subscriberKind = item.ops.first { $0.op == "subscriber" && $0.subscriber == nil }?.kind ?? "recording"
        guard ["recording", "sink", "assign"].contains(subscriberKind) else {
            unusable("the subscriber \(subscriberKind)")
        }
        var cancellable: AnyCancellable?
        let target = CombineFuzzTarget { subscriber.log.append("assigned \($0)") }
        let willChange: AnyCancellable? = ["published", "assignPublished"].contains(kind)
            ? object.objectWillChange.sink { [weak object] in
                if let object { subscriber.log.append("willChange \(object.value)") }
            } : nil
        var attached = false
        func attach() {
            if !attached {
                attached = true
                switch subscriberKind {
                case "recording": stream.subscribe(subscriber)
                case "sink":
                    cancellable = stream.sink(receiveCompletion: subscriber.receive(completion:), receiveValue: {
                        _ = subscriber.receive($0)
                    })
                default:
                    cancellable = stream.replaceError(with: 0).assign(to: \.value, on: target)
                }
            }
        }
        // Without a `subscribe` among the events the subscriber is attached before the first.
        for id in ids where !item.ops.contains(where: { $0.op == "subscribe" && ($0.subscriber ?? 0) == id }) {
            if id == 0 { attach() } else { attachNumbered(id) }
        }
        for op in item.ops {
            switch op.op {
            case "source", "demand", "subscriber", "operator":
                continue
            case "subscribe", "send", "finish", "fail", "request", "cancel", "connect", "disconnect", "advance":
                let label = "> " + op.op + (op.subscriber.map { " subscriber \($0)" } ?? "")
                for id in ids { subscribers[id]?.log.append(label) }
            default:
                unusable("the operation \(op.op)")
            }
            let target = op.to ?? 0
            let side = sides[target]
            if target != 0 && side == nil {
                continue  // a side that no operator of the chain has: README.md, "A case"
            }
            switch op.op {
            case "advance":
                clock.advance(op.ticks ?? 0)
            case "subscribe":
                if let id = op.subscriber, id != 0 { attachNumbered(id) } else { attach() }
            case "connect":
                let id = op.connection ?? 1
                if let connect = connections[id] { connected[id, default: []].append(connect()) }
            case "disconnect":
                for connection in connected.removeValue(forKey: op.connection ?? 1) ?? [] { connection.cancel() }
            case "send":
                let value = op.value ?? 0
                if let side {
                    side.send(value)
                } else {
                    switch kind {
                    case "text": text.send(op.text ?? String(value))
                    case "current": current.send(value)
                    case "passthrough": passthrough.send(value)
                    case "published": object.value = value
                    case "assignPublished": assigned.send(value)
                    case "future": promise?(.success(value))
                    default: break
                    }
                    if kind == "published" || kind == "assignPublished" {
                        subscriber.log.append("property \(object.value)")
                    }
                }
            case "finish", "fail":
                let completion: Subscribers.Completion<CombineFuzzFailure> =
                    op.op == "finish" ? .finished : .failure(CombineFuzzFailure(code: op.code ?? 0))
                if let side {
                    side.send(completion: completion)
                } else {
                    switch kind {
                    case "text":
                        text.send(completion: op.op == "finish" ? .finished : .failure(CombineFuzzOtherFailure(code: op.code ?? 0)))
                    case "current": current.send(completion: completion)
                    case "passthrough": passthrough.send(completion: completion)
                    case "assignPublished":
                        if op.op == "finish" { assigned.send(completion: .finished) }
                    case "future":
                        if op.op == "fail" { promise?(.failure(CombineFuzzFailure(code: op.code ?? 0))) }
                    default: break
                    }
                }
            case "request":
                subscribers[op.subscriber ?? 0]?.subscription?.request(demand(op.count))
            default:
                subscribers[op.subscriber ?? 0]?.subscription?.cancel()
                if (op.subscriber ?? 0) == 0 { cancellable?.cancel() }
            }
        }
        if kind == "deferred" { subscriber.log.append("factory calls \(factoryCalls)") }
        withExtendedLifetime((willChange, cancellable, object)) {}
        withExtendedLifetime(connected) {}
        if ids.count == 1 { return subscriber.log }
        return ids.flatMap { id in ["subscriber \(id)"] + (subscribers[id]?.log ?? []) }
    }
}
