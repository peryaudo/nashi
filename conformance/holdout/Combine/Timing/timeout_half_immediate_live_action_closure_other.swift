// SPDX-License-Identifier: Apache-2.0
// Ended the process, case B4 with the closure: as timeout_half_immediate_live_action_closure with the interval 30, options 9, and the other error case.
// The public set observes the same behavior with other inputs in timeout_half_immediate_live_action_closure.
import Combine
import ProbeKit

func probe_Combine_Timing_timeout_half_immediate_live_action_closure_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
        case numbered(Int)
    }
    enum Text {
        static func demand(_ demand: Subscribers.Demand) -> String {
            if demand == .unlimited { return "unlimited" }
            return "max \(demand.max ?? -1)"
        }
        static func completion<F: Error>(_ completion: Subscribers.Completion<F>) -> String {
            switch completion {
            case .finished: return "finished"
            case .failure(let error): return "failure \(error)"
            }
        }
    }
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    final class Counter {
        var value = 0
    }
    final class Tap {
        var lines: [String] = []
    }
    struct Opt {
        let tag: Int
        init(_ tag: Int) {
            self.tag = tag
        }
        static func text(_ options: Opt?) -> String {
            guard let options else { return "options nil" }
            return "options \(options.tag)"
        }
    }
    struct PStride: SignedNumeric, Comparable, SchedulerTimeIntervalConvertible, CustomStringConvertible {
        typealias Magnitude = Int
        var value: Int
        init(_ value: Int) {
            self.value = value
        }
        init(integerLiteral value: Int) {
            self.value = value
        }
        init?<T: BinaryInteger>(exactly source: T) {
            guard let value = Int(exactly: source) else { return nil }
            self.value = value
        }
        var magnitude: Int {
            return value < 0 ? 0 - value : value
        }
        var description: String {
            return "stride \(value)"
        }
        static func == (lhs: PStride, rhs: PStride) -> Bool {
            return lhs.value == rhs.value
        }
        static func < (lhs: PStride, rhs: PStride) -> Bool {
            return lhs.value < rhs.value
        }
        static func + (lhs: PStride, rhs: PStride) -> PStride {
            return PStride(lhs.value + rhs.value)
        }
        static func - (lhs: PStride, rhs: PStride) -> PStride {
            return PStride(lhs.value - rhs.value)
        }
        static func * (lhs: PStride, rhs: PStride) -> PStride {
            return PStride(lhs.value * rhs.value)
        }
        static func *= (lhs: inout PStride, rhs: PStride) {
            lhs = lhs * rhs
        }
        static func seconds(_ s: Int) -> PStride {
            return PStride(s * 1000)
        }
        static func seconds(_ s: Double) -> PStride {
            return PStride(Int(s * 1000))
        }
        static func milliseconds(_ ms: Int) -> PStride {
            return PStride(ms)
        }
        static func microseconds(_ us: Int) -> PStride {
            return PStride(us / 1000)
        }
        static func nanoseconds(_ ns: Int) -> PStride {
            return PStride(ns / 1_000_000)
        }
    }
    struct PTime: Strideable {
        var value: Int
        var tap: Tap?
        init(_ value: Int, _ tap: Tap? = nil) {
            self.value = value
            self.tap = tap
        }
        func distance(to other: PTime) -> PStride {
            tap?.lines.append("distance from \(value) to \(other.value)")
            return PStride(other.value - value)
        }
        func advanced(by n: PStride) -> PTime {
            tap?.lines.append("advanced \(value) by \(n.value)")
            return PTime(value + n.value, tap)
        }
        static func == (lhs: PTime, rhs: PTime) -> Bool {
            return lhs.value == rhs.value
        }
        static func < (lhs: PTime, rhs: PTime) -> Bool {
            return lhs.value < rhs.value
        }
    }
    final class Ticket: Cancellable {
        let onCancel: () -> Void
        init(_ onCancel: @escaping () -> Void) {
            self.onCancel = onCancel
        }
        func cancel() {
            onCancel()
        }
    }
    struct Entry {
        let date: Int?
        let interval: Int?
        let action: () -> Void
        var runs: Int
        var cancelled: Bool
    }
    final class Clock: Scheduler {
        typealias SchedulerTimeType = PTime
        typealias SchedulerOptions = Opt
        let log: Log
        let name: String
        var current = 1000
        var step = 0
        var tap: Tap?
        var nowReads = 0
        var toleranceReads = 0
        var entries: [Entry] = []
        var callLines: [String] = []
        var cancelCount = 0
        var lastFired: Int?
        init(_ log: Log, _ name: String = "clock") {
            self.log = log
            self.name = name
        }
        var now: PTime {
            nowReads += 1
            let value = current
            current += step
            return PTime(value, tap)
        }
        var minimumTolerance: PStride {
            toleranceReads += 1
            return PStride(7)
        }
        var calls: Int {
            return entries.count
        }
        var stored: Int {
            return entries.filter { !$0.cancelled && ($0.interval != nil || $0.runs == 0) }.count
        }
        func store(_ line: String, date: Int?, interval: Int?, _ action: @escaping () -> Void) -> Int {
            let index = entries.count
            callLines.append(line)
            log.add("\(name) #\(index) \(line) at now \(current)")
            entries.append(Entry(date: date, interval: interval, action: action, runs: 0, cancelled: false))
            return index
        }
        func schedule(options: Opt?, _ action: @escaping () -> Void) {
            _ = store("schedule \(Opt.text(options))", date: nil, interval: nil, action)
        }
        func schedule(after date: PTime, tolerance: PStride, options: Opt?, _ action: @escaping () -> Void) {
            _ = store("schedule after \(date.value) tolerance \(tolerance.value) \(Opt.text(options))", date: date.value, interval: nil, action)
        }
        func schedule(after date: PTime, interval: PStride, tolerance: PStride, options: Opt?, _ action: @escaping () -> Void) -> any Cancellable {
            let index = store("schedule after \(date.value) interval \(interval.value) tolerance \(tolerance.value) \(Opt.text(options))", date: date.value, interval: interval.value, action)
            return Ticket { self.cancelEntry(index) }
        }
        func cancelEntry(_ index: Int) {
            entries[index].cancelled = true
            cancelCount += 1
            log.add("\(name) #\(index) cancelled at now \(current)")
        }
        func fire(_ index: Int, _ how: String) {
            log.add("\(name) runs #\(index) \(how) at now \(current)")
            entries[index].runs += 1
            lastFired = index
            let action = entries[index].action
            action()
            log.add("\(name) ran #\(index)")
        }
        func run(_ index: Int) {
            guard index >= 0, index < entries.count else {
                log.add("\(name) has no action #\(index)")
                return
            }
            fire(index, "by hand")
        }
        func runLast() {
            run(entries.count - 1)
        }
        func runLastFired() {
            guard let lastFired else {
                log.add("\(name) has run no action")
                return
            }
            run(lastFired)
        }
        func runReversed() {
            for index in entries.indices.reversed() {
                run(index)
            }
        }
        func due(_ entry: Entry) -> Int? {
            if entry.cancelled { return nil }
            if let interval = entry.interval {
                return (entry.date ?? current) + entry.runs * interval
            }
            if entry.runs > 0 { return nil }
            return entry.date ?? current
        }
        func advance(to target: Int) {
            var budget = 100
            while true {
                var best: (date: Int, index: Int)?
                for index in entries.indices {
                    guard let date = due(entries[index]), date <= target else { continue }
                    if let found = best, found.date <= date { continue }
                    best = (date, index)
                }
                guard let next = best else { break }
                if budget == 0 {
                    log.add("\(name) stops: more than 100 runs in one advance")
                    break
                }
                budget -= 1
                if next.date > current { current = next.date }
                fire(next.index, "due \(next.date)")
            }
            if target > current { current = target }
            log.add("-- advanced to \(target)")
        }
        func state(_ label: String) {
            log.add("-- \(label): calls \(calls), stored \(stored), cancels \(cancelCount), now \(current), now reads \(nowReads), tolerance reads \(toleranceReads)")
        }
    }
    final class Half: Scheduler {
        typealias SchedulerTimeType = PTime
        typealias SchedulerOptions = Opt
        let log: Log
        let name: String
        var current = 1000
        var nowReads = 0
        var toleranceReads = 0
        var entries: [Entry] = []
        var cancelCount = 0
        init(_ log: Log, _ name: String = "half") {
            self.log = log
            self.name = name
        }
        var now: PTime {
            nowReads += 1
            return PTime(current)
        }
        var minimumTolerance: PStride {
            toleranceReads += 1
            return PStride(7)
        }
        var calls: Int {
            return entries.count
        }
        var stored: Int {
            return entries.filter { $0.interval != nil }.count
        }
        var live: Int {
            return entries.filter { $0.interval != nil && !$0.cancelled }.count
        }
        func store(_ line: String, date: Int?, interval: Int?, _ action: @escaping () -> Void) -> Int {
            let index = entries.count
            log.add("\(name) #\(index) \(line) at now \(current)")
            entries.append(Entry(date: date, interval: interval, action: action, runs: 0, cancelled: false))
            return index
        }
        func schedule(options: Opt?, _ action: @escaping () -> Void) {
            let index = store("schedule \(Opt.text(options))", date: nil, interval: nil, action)
            fire(index, "inside the call")
        }
        func schedule(after date: PTime, tolerance: PStride, options: Opt?, _ action: @escaping () -> Void) {
            let index = store("schedule after \(date.value) tolerance \(tolerance.value) \(Opt.text(options))", date: date.value, interval: nil, action)
            fire(index, "inside the call")
        }
        func schedule(after date: PTime, interval: PStride, tolerance: PStride, options: Opt?, _ action: @escaping () -> Void) -> any Cancellable {
            let index = store("schedule after \(date.value) interval \(interval.value) tolerance \(tolerance.value) \(Opt.text(options))", date: date.value, interval: interval.value, action)
            return Ticket { self.cancelEntry(index) }
        }
        func cancelEntry(_ index: Int) {
            entries[index].cancelled = true
            cancelCount += 1
            log.add("\(name) #\(index) cancelled at now \(current)")
        }
        func fire(_ index: Int, _ how: String) {
            log.add("\(name) runs #\(index) \(how) at now \(current)")
            entries[index].runs += 1
            let action = entries[index].action
            action()
            log.add("\(name) ran #\(index)")
        }
        func run(_ index: Int) {
            guard index >= 0, index < entries.count else {
                log.add("\(name) has no action #\(index)")
                return
            }
            fire(index, "by hand")
        }
        func firstRepeating() -> Int {
            return entries.firstIndex { $0.interval != nil } ?? -1
        }
        func lastRepeating() -> Int {
            return entries.lastIndex { $0.interval != nil } ?? -1
        }
        func state(_ label: String) {
            log.add("-- \(label): calls \(calls), stored \(stored), live \(live), cancels \(cancelCount), now \(current), now reads \(nowReads), tolerance reads \(toleranceReads)")
        }
    }
    final class UpSub: Subscription {
        let log: Log
        let name: String
        init(_ log: Log, _ name: String) {
            self.log = log
            self.name = name
        }
        func request(_ demand: Subscribers.Demand) {
            log.add("\(name) request \(Text.demand(demand))")
        }
        func cancel() {
            log.add("\(name) cancel")
        }
    }
    final class Source<Output, Failure: Error>: Publisher {
        let log: Log
        let name: String
        var subscribers: [AnySubscriber<Output, Failure>] = []
        init(_ log: Log, _ name: String = "up") {
            self.log = log
            self.name = name
        }
        var count: Int {
            return subscribers.count
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            log.add("\(name) gets subscriber")
            subscribers.append(AnySubscriber(subscriber))
        }
        func handOver(_ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("\(name) has no subscriber \(index)")
                return
            }
            log.add("\(name) hands over \(index)")
            subscribers[index].receive(subscription: UpSub(log, "\(name) subscription \(index)"))
            log.add("\(name) handed over \(index)")
        }
        @discardableResult
        func send(_ value: Output, _ index: Int = 0) -> String {
            guard index < subscribers.count else {
                log.add("\(name) has no subscriber \(index)")
                return "no subscriber"
            }
            log.add("\(name) sends \(value)")
            let demand = Text.demand(subscribers[index].receive(value))
            log.add("\(name) gets back \(demand)")
            return demand
        }
        func finish(_ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("\(name) has no subscriber \(index)")
                return
            }
            log.add("\(name) sends finished")
            subscribers[index].receive(completion: .finished)
            log.add("\(name) finish returned")
        }
        func fail(_ error: Failure, _ index: Int = 0) {
            guard index < subscribers.count else {
                log.add("\(name) has no subscriber \(index)")
                return
            }
            log.add("\(name) sends failure \(error)")
            subscribers[index].receive(completion: .failure(error))
            log.add("\(name) fail returned")
        }
    }
    final class Down<Input, Failure: Error>: Subscriber {
        let log: Log
        let name: String
        let clock: Clock?
        var subscription: (any Subscription)?
        var answer: Subscribers.Demand = .none
        var onValue: ((Input) -> Void)?
        init(_ log: Log, _ clock: Clock?, _ name: String = "down") {
            self.log = log
            self.clock = clock
            self.name = name
        }
        var when: String {
            guard let clock else { return "" }
            return " at \(clock.current)"
        }
        func receive(subscription: any Subscription) {
            log.add("\(name) gets subscription\(when)")
            self.subscription = subscription
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.add("\(name) gets \(input)\(when)")
            onValue?(input)
            log.add("\(name) returns \(Text.demand(answer))")
            return answer
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            log.add("\(name) gets \(Text.completion(completion))\(when)")
        }
        func request(_ demand: Subscribers.Demand) {
            guard let subscription else {
                log.add("\(name) has no subscription to request \(Text.demand(demand))")
                return
            }
            log.add("\(name) requests \(Text.demand(demand))")
            subscription.request(demand)
            log.add("\(name) request returned")
        }
        func cancel() {
            guard let subscription else {
                log.add("\(name) has no subscription to cancel")
                return
            }
            log.add("\(name) cancels")
            subscription.cancel()
            log.add("\(name) cancel returned")
        }
    }
    let log = Log()
    let half = Half(log)
    let counter = Counter()
    let subject = PassthroughSubject<Int, Oops>()
    let publisher = subject.timeout(30, scheduler: half, options: Opt(9), customError: { counter.value += 1; log.add("closure called \(counter.value)"); return .bang })
    let cancellable = publisher.sink(receiveCompletion: { log.add("sink gets \(Text.completion($0)), scheduler calls \(half.calls)") }, receiveValue: { log.add("sink gets \($0), scheduler calls \(half.calls)") })
    half.state("after sink")
    half.run(half.lastRepeating())
    half.state("after the action")
    r.record("closure calls", counter.value)
    r.record("events", log.events)
    withExtendedLifetime((publisher, subject, half, cancellable)) {}
}
