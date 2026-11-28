// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a scheduler's own schedule(_:) and schedule(after:_:) are called through a function generic over Scheduler (the members are requirements) or the protocol's (they are not) (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Schedulers_sched_convenience_through_generic(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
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
        static func describe(_ value: Any?) -> String {
            guard let value else { return "<nil>" }
            return (value as? any CustomStringConvertible)?.description ?? "<not describable>"
        }
        static func playground(_ value: Any?) -> String {
            guard let shown = (value as? any CustomPlaygroundDisplayConvertible)?.playgroundDescription else { return "<none>" }
            return (shown as? String) ?? "<not a string>"
        }
    }
    final class Log {
        var events: [String] = []
        func add(_ line: String) {
            events.append(line)
        }
    }
    struct Opt: Equatable {
        let tag: Int
        init(_ tag: Int) {
            self.tag = tag
        }
        static func text(_ options: Opt?) -> String {
            guard let options else { return "options nil" }
            return "options \(options.tag)"
        }
    }
    struct PStride: SignedNumeric, Comparable, SchedulerTimeIntervalConvertible {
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
        init(_ value: Int) {
            self.value = value
        }
        func distance(to other: PTime) -> PStride {
            return PStride(other.value - value)
        }
        func advanced(by n: PStride) -> PTime {
            return PTime(value + n.value)
        }
        static func == (lhs: PTime, rhs: PTime) -> Bool {
            return lhs.value == rhs.value
        }
        static func < (lhs: PTime, rhs: PTime) -> Bool {
            return lhs.value < rhs.value
        }
    }
    final class Ticket: Cancellable {
        let log: Log
        let name: String
        var cancels = 0
        init(_ log: Log, _ name: String) {
            self.log = log
            self.name = name
        }
        func cancel() {
            cancels += 1
            log.add("\(name) cancel")
        }
    }
    final class Sched: Scheduler {
        typealias SchedulerTimeType = PTime
        typealias SchedulerOptions = Opt
        let name: String
        let log: Log
        let synchronous: Bool
        var actions: [() -> Void] = []
        var runs: [Int] = []
        var tickets: [Ticket] = []
        var calls = 0
        var nowReads = 0
        var toleranceReads = 0
        init(_ name: String, _ log: Log, synchronous: Bool = false) {
            self.name = name
            self.log = log
            self.synchronous = synchronous
        }
        var now: PTime {
            nowReads += 1
            return PTime(1000)
        }
        var minimumTolerance: PStride {
            toleranceReads += 1
            return PStride(7)
        }
        var pending: Int {
            return runs.filter { $0 == 0 }.count
        }
        func store(_ line: String, _ action: @escaping () -> Void) -> Int {
            calls += 1
            log.add("\(name) \(line)")
            actions.append(action)
            runs.append(0)
            let index = actions.count - 1
            if synchronous { run(index) }
            return index
        }
        func schedule(options: Opt?, _ action: @escaping () -> Void) {
            _ = store("schedule \(Opt.text(options))", action)
        }
        func schedule(after date: PTime, tolerance: PStride, options: Opt?, _ action: @escaping () -> Void) {
            _ = store("schedule after \(date.value) tolerance \(tolerance.value) \(Opt.text(options))", action)
        }
        func schedule(after date: PTime, interval: PStride, tolerance: PStride, options: Opt?, _ action: @escaping () -> Void) -> any Cancellable {
            let index = store("schedule after \(date.value) interval \(interval.value) tolerance \(tolerance.value) \(Opt.text(options))", action)
            let ticket = Ticket(log, "\(name) ticket \(index)")
            tickets.append(ticket)
            return ticket
        }
        func run(_ index: Int) {
            guard index >= 0, index < actions.count else {
                log.add("\(name) has no action \(index)")
                return
            }
            log.add("\(name) runs \(index)")
            runs[index] += 1
            actions[index]()
            log.add("\(name) ran \(index)")
        }
        @discardableResult
        func runNext() -> Bool {
            guard let index = runs.firstIndex(of: 0) else { return false }
            run(index)
            return true
        }
        func drain() {
            var budget = 64
            while budget > 0, runNext() {
                budget -= 1
            }
        }
        func runReversed() {
            for index in (0..<actions.count).reversed() where runs[index] == 0 {
                run(index)
            }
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
        var seen: [Any] = []
        var subscriptions: [UpSub] = []
        init(_ log: Log, _ name: String) {
            self.log = log
            self.name = name
        }
        var count: Int {
            return subscribers.count
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            log.add("\(name) gets subscriber")
            seen.append(subscriber)
            subscribers.append(AnySubscriber(subscriber))
        }
        @discardableResult
        func handOver(_ index: Int = 0) -> UpSub? {
            guard index < subscribers.count else {
                log.add("\(name) has no subscriber \(index)")
                return nil
            }
            let subscription = UpSub(log, "\(name) subscription \(index)")
            subscriptions.append(subscription)
            log.add("\(name) hands over \(index)")
            subscribers[index].receive(subscription: subscription)
            log.add("\(name) handed over \(index)")
            return subscription
        }
        @discardableResult
        func send(_ value: Output, _ index: Int = 0) -> Subscribers.Demand? {
            guard index < subscribers.count else {
                log.add("\(name) has no subscriber \(index)")
                return nil
            }
            log.add("\(name) sends \(value)")
            let demand = subscribers[index].receive(value)
            log.add("\(name) gets back \(Text.demand(demand))")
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
        var subscription: (any Subscription)?
        var answer: Subscribers.Demand = .none
        var onValue: ((Input) -> Void)?
        init(_ log: Log, _ name: String = "down") {
            self.log = log
            self.name = name
        }
        func receive(subscription: any Subscription) {
            log.add("\(name) gets subscription")
            self.subscription = subscription
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.add("\(name) gets \(input)")
            onValue?(input)
            log.add("\(name) returns \(Text.demand(answer))")
            return answer
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            log.add("\(name) gets \(Text.completion(completion))")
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
    final class Own: Scheduler {
        typealias SchedulerTimeType = PTime
        typealias SchedulerOptions = Opt
        let log: Log
        init(_ log: Log) {
            self.log = log
        }
        var now: PTime {
            return PTime(1000)
        }
        var minimumTolerance: PStride {
            return PStride(7)
        }
        func schedule(options: Opt?, _ action: @escaping () -> Void) {
            log.add("required schedule \(Opt.text(options))")
        }
        func schedule(after date: PTime, tolerance: PStride, options: Opt?, _ action: @escaping () -> Void) {
            log.add("required schedule after \(date.value) tolerance \(tolerance.value) \(Opt.text(options))")
        }
        func schedule(after date: PTime, interval: PStride, tolerance: PStride, options: Opt?, _ action: @escaping () -> Void) -> any Cancellable {
            log.add("required schedule after \(date.value) interval \(interval.value) tolerance \(tolerance.value) \(Opt.text(options))")
            return Ticket(log, "ticket")
        }
        func schedule(_ action: @escaping () -> Void) {
            log.add("own schedule")
        }
        func schedule(after date: PTime, _ action: @escaping () -> Void) {
            log.add("own schedule after \(date.value)")
        }
    }
    func generic<S: Scheduler>(_ scheduler: S, _ date: S.SchedulerTimeType) {
        scheduler.schedule {}
        scheduler.schedule(after: date) {}
    }
    let own = Own(log)
    log.add("-- direct")
    own.schedule {}
    own.schedule(after: PTime(5000)) {}
    log.add("-- generic")
    generic(own, PTime(5000))
    r.record("events", log.events)
}
