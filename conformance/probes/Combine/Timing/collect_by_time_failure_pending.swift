// SPDX-License-Identifier: Apache-2.0
// Observe failure with a pending nonempty array before the deadline.
import Combine
import ProbeKit

func probe_Combine_Timing_collect_by_time_failure_pending(_ r: Recorder) {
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
    final class Ticket: Cancellable {
        let onCancel: () -> Void
        init(_ onCancel: @escaping () -> Void) { self.onCancel = onCancel }
        func cancel() { onCancel() }
    }
    final class Entry {
        var date: Int
        let interval: Int?
        let action: () -> Void
        var cancelled = false
        init(date: Int, interval: Int?, action: @escaping () -> Void) {
            self.date = date
            self.interval = interval
            self.action = action
        }
    }
    final class Clock: Scheduler {
        struct Instant: Strideable {
            let tick: Int
            func distance(to other: Instant) -> PStride { PStride(other.tick - tick) }
            func advanced(by stride: PStride) -> Instant { Instant(tick: tick + stride.value) }
            static func < (lhs: Instant, rhs: Instant) -> Bool { lhs.tick < rhs.tick }
        }
        typealias SchedulerTimeType = Instant
        typealias SchedulerOptions = Never
        var tick = 0
        var events: [String] = []
        var entries: [Entry] = []
        var now: Instant {
            events.append("now at \(tick)")
            return Instant(tick: tick)
        }
        var minimumTolerance: PStride {
            events.append("minimum tolerance at \(tick)")
            return 0
        }
        func schedule(options: Never?, _ action: @escaping () -> Void) {
            events.append("schedule at \(tick)")
            entries.append(Entry(date: tick, interval: nil, action: action))
        }
        func schedule(after date: Instant, tolerance: PStride, options: Never?, _ action: @escaping () -> Void) {
            events.append("schedule after \(date.tick) tolerance \(tolerance.value) at \(tick)")
            entries.append(Entry(date: date.tick, interval: nil, action: action))
        }
        func schedule(after date: Instant, interval: PStride, tolerance: PStride, options: Never?, _ action: @escaping () -> Void) -> any Cancellable {
            let entry = Entry(date: date.tick, interval: interval.value, action: action)
            let index = entries.count
            events.append("schedule repeating #\(index) from \(date.tick) every \(interval.value) tolerance \(tolerance.value) at \(tick)")
            entries.append(entry)
            return Ticket { [weak self] in
                entry.cancelled = true
                if let self { self.events.append("cancel schedule #\(index) at \(self.tick)") }
            }
        }
        func advance(to target: Int) {
            events.append("advance to \(target)")
            for _ in 0..<100 {
                guard let index = entries.indices.filter({
                    !entries[$0].cancelled && entries[$0].date <= target
                }).min(by: { entries[$0].date < entries[$1].date }) else {
                    tick = target
                    return
                }
                let entry = entries[index]
                tick = max(tick, entry.date)
                events.append("run #\(index) at \(tick)")
                if let interval = entry.interval {
                    entry.date += interval
                } else {
                    entry.cancelled = true
                }
                entry.action()
            }
            events.append("advance exhausted action budget")
            tick = target
        }
    }
    enum Oops: Error { case boom }
    final class Down: Subscriber {
        typealias Input = [Int]
        typealias Failure = Oops
        let clock: Clock
        var subscription: (any Subscription)?
        var arrays: [[Int]] = []
        init(_ clock: Clock) { self.clock = clock }
        func receive(subscription: any Subscription) {
            clock.events.append("down subscription at \(clock.tick)")
            self.subscription = subscription
        }
        func receive(_ input: [Int]) -> Subscribers.Demand {
            arrays.append(input)
            clock.events.append("down value \(input) at \(clock.tick)")
            return .none
        }
        func receive(completion: Subscribers.Completion<Oops>) {
            switch completion {
            case .finished:
                clock.events.append("down finished at \(clock.tick)")
            case .failure(.boom):
                clock.events.append("down failure boom at \(clock.tick)")
            }
        }
        func request(_ count: Int) {
            clock.events.append("down request \(count) at \(clock.tick)")
            subscription?.request(.max(count))
        }
        func cancel() {
            clock.events.append("down cancel at \(clock.tick)")
            subscription?.cancel()
        }
    }
    let clock = Clock()
    let up = PassthroughSubject<Int, Oops>()
    let down = Down(clock)
    let publisher = up.handleEvents(
        receiveCancel: { clock.events.append("up cancel at \(clock.tick)") },
        receiveRequest: { demand in
            let count = demand.max.map { String($0) } ?? "unlimited"
            clock.events.append("up request \(count) at \(clock.tick)")
        }
    ).collect(.byTime(clock, 3))
    publisher.subscribe(down)
    func send(_ value: Int) {
        clock.events.append("up send \(value) at \(clock.tick)")
        up.send(value)
    }
    down.request(1)
    send(81)
    clock.advance(to: 2)
    clock.events.append("up failure at \(clock.tick)")
    up.send(completion: .failure(.boom))
    clock.events.append("up failure returned at \(clock.tick)")
    clock.advance(to: 6)
    r.record("arrays", down.arrays)
    r.record("events", clock.events)
    withExtendedLifetime((publisher, up, down, clock)) {}
}
