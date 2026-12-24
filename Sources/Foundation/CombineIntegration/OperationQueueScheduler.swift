// SPDX-License-Identifier: Apache-2.0
// OperationQueue as a Combine scheduler (docs/spec/Combine/FoundationIntegration.md, Q1 to Q12).
import Combine
import Dispatch
import FoundationEssentials
internal import NashiRuntime

@available(iOS 13.0, *)
extension OperationQueue: Scheduler {
    public struct SchedulerTimeType: Strideable, Codable, Hashable, Sendable {
        private enum CodingKeys: String, CodingKey { case date }

        public var date: Date

        public init(_ date: Date) {
            self.date = date
        }

        public func distance(to other: OperationQueue.SchedulerTimeType) -> OperationQueue.SchedulerTimeType.Stride {
            Stride(other.date.timeIntervalSince(date))
        }

        public func advanced(by n: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType {
            Self(date.addingTimeInterval(n.timeInterval))
        }

        public static func == (lhs: OperationQueue.SchedulerTimeType, rhs: OperationQueue.SchedulerTimeType) -> Bool {
            lhs.date == rhs.date
        }

        public static func < (lhs: OperationQueue.SchedulerTimeType, rhs: OperationQueue.SchedulerTimeType) -> Bool {
            lhs.date < rhs.date
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(date)
        }

        public init(from decoder: any Decoder) throws {
            date = try decoder.container(keyedBy: CodingKeys.self).decode(Date.self, forKey: .date)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(date, forKey: .date)
        }

        public struct Stride: ExpressibleByFloatLiteral, Comparable, SignedNumeric, Codable, SchedulerTimeIntervalConvertible, Sendable {
            public typealias FloatLiteralType = TimeInterval
            public typealias IntegerLiteralType = TimeInterval
            public typealias Magnitude = TimeInterval

            private enum CodingKeys: String, CodingKey { case magnitude }

            public var magnitude: TimeInterval

            public var timeInterval: TimeInterval {
                magnitude
            }

            public init(_ timeInterval: TimeInterval) {
                magnitude = timeInterval
            }

            public init?<T>(exactly source: T) where T: BinaryInteger {
                guard let value = TimeInterval(exactly: source) else { return nil }
                self.init(value)
            }

            public init(floatLiteral value: TimeInterval) {
                self.init(value)
            }

            public init(integerLiteral value: TimeInterval) {
                self.init(value)
            }

            public init(from decoder: any Decoder) throws {
                magnitude = try decoder.container(keyedBy: CodingKeys.self).decode(TimeInterval.self, forKey: .magnitude)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(magnitude, forKey: .magnitude)
            }

            public static func seconds(_ s: Int) -> OperationQueue.SchedulerTimeType.Stride {
                Self(TimeInterval(s))
            }

            public static func seconds(_ s: Double) -> OperationQueue.SchedulerTimeType.Stride {
                Self(s)
            }

            public static func milliseconds(_ ms: Int) -> OperationQueue.SchedulerTimeType.Stride {
                Self(TimeInterval(ms) / 1e3)
            }

            public static func microseconds(_ us: Int) -> OperationQueue.SchedulerTimeType.Stride {
                Self(TimeInterval(us) / 1e6)
            }

            public static func nanoseconds(_ ns: Int) -> OperationQueue.SchedulerTimeType.Stride {
                Self(TimeInterval(ns) / 1e9)
            }

            public static func == (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> Bool {
                lhs.magnitude == rhs.magnitude
            }

            public static func < (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> Bool {
                lhs.magnitude < rhs.magnitude
            }

            public static func + (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType.Stride {
                Self(lhs.magnitude + rhs.magnitude)
            }

            public static func - (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType.Stride {
                Self(lhs.magnitude - rhs.magnitude)
            }

            public static func * (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType.Stride {
                Self(lhs.magnitude * rhs.magnitude)
            }

            public static func += (lhs: inout OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) {
                lhs = lhs + rhs
            }

            public static func -= (lhs: inout OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) {
                lhs = lhs - rhs
            }

            public static func *= (lhs: inout OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) {
                lhs = lhs * rhs
            }
        }
    }

    public struct SchedulerOptions: Sendable {}

    public var now: OperationQueue.SchedulerTimeType {
        Self.SchedulerTimeType(integrationDateNow())
    }

    public var minimumTolerance: OperationQueue.SchedulerTimeType.Stride {
        .zero
    }

    public func schedule(options: OperationQueue.SchedulerOptions?, _ action: @escaping () -> Void) {
        addOperation(BlockOperation { [work = IntegrationAction(action)] in work.call() })
    }

    public func schedule(after date: OperationQueue.SchedulerTimeType, tolerance: OperationQueue.SchedulerTimeType.Stride, options: OperationQueue.SchedulerOptions?, _ action: @escaping () -> Void) {
        let operation = ScheduledQueueOperation(IntegrationAction(action))
        addOperation(operation)
        let deadline = integrationDeadline(for: date.date)
        if let clock = SessionClock.shared {
            clock.schedule(after: clock.nanoseconds(until: deadline)) { operation.makeReady() }
            return
        }
        DispatchQueue.global().asyncAfter(deadline: deadline) { operation.makeReady() }
    }

    public func schedule(after date: OperationQueue.SchedulerTimeType, interval: OperationQueue.SchedulerTimeType.Stride, tolerance: OperationQueue.SchedulerTimeType.Stride, options: OperationQueue.SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        let repeating = RepeatingQueueAction(action)
        let operation = ScheduledQueueOperation(IntegrationAction(repeating.run))
        operation.completionBlock = { repeating.deliveryCompleted() }
        addOperation(operation)
        let fire: @Sendable () -> Void = { [weak self] in
            if operation.makeReady() { return }
            guard let self, repeating.reserveDelivery() else { return }
            let next = BlockOperation { repeating.run() }
            next.completionBlock = { repeating.deliveryCompleted() }
            self.addOperation(next)
        }
        let stop: @Sendable () -> Void
        if let clock = SessionClock.shared {
            let step = DispatchQueue.SchedulerTimeType.Stride.seconds(interval.timeInterval).magnitude
            // A NaN interval never repeats.
            let repetition = clock.repeating(after: clock.nanoseconds(until: integrationDeadline(for: date.date)),
                                             every: interval.timeInterval.isNaN ? Int64.max : Int64(max(1, step)), fire)
            stop = { repetition.cancel() }
        } else {
            let source = DispatchSource.makeTimerSource()
            source.schedule(deadline: integrationDeadline(for: date.date), repeating: queueRepeatInterval(interval.timeInterval),
                            leeway: .nanoseconds(max(0, DispatchQueue.SchedulerTimeType.Stride.seconds(tolerance.timeInterval).magnitude)))
            source.setEventHandler(handler: fire)
            source.resume()
            nonisolated(unsafe) let held = source
            stop = { held.cancel() }
        }
        return AnyCancellable {
            repeating.cancel()
            operation.cancel()
            stop()
        }
    }
}

private func integrationDeadline(for date: Date) -> DispatchTime {
    let delay = date.timeIntervalSince(integrationDateNow())
    let now = SessionClock.shared.map { DispatchTime(uptimeNanoseconds: $0.dispatchUptimeNanoseconds) } ?? .now()
    return now + .nanoseconds(max(0, DispatchQueue.SchedulerTimeType.Stride.seconds(delay).magnitude))
}

private func queueRepeatInterval(_ seconds: TimeInterval) -> DispatchTimeInterval {
    if seconds.isNaN { return .never }
    return .nanoseconds(max(1, DispatchQueue.SchedulerTimeType.Stride.seconds(seconds).magnitude))
}

private final class ScheduledQueueOperation: Operation, @unchecked Sendable {
    let action: IntegrationAction
    private var ready = false

    init(_ action: IntegrationAction) {
        self.action = action
        super.init()
    }

    override var isReady: Bool {
        operationLock.held { (ready || isCancelled) && super.isReady }
    }

    @discardableResult
    func makeReady() -> Bool {
        let changed = operationLock.held {
            guard !ready else { return false }
            ready = true
            return true
        }
        if changed { OperationQueue.operationsChanged() }
        return changed
    }

    override func main() {
        action.call()
    }
}

private final class RepeatingQueueAction: @unchecked Sendable {
    private let lock = NSLock()
    private var action: (() -> Void)?
    private var deliveryPending = true

    init(_ action: @escaping () -> Void) {
        self.action = action
    }

    func reserveDelivery() -> Bool {
        lock.withLock {
            guard action != nil, !deliveryPending else { return false }
            deliveryPending = true
            return true
        }
    }

    func deliveryCompleted() {
        lock.withLock { deliveryPending = false }
    }

    func run() {
        let action = lock.withLock { self.action }
        action?()
    }

    func cancel() {
        let action = lock.withLock {
            let action = self.action
            self.action = nil
            return action
        }
        withExtendedLifetime(action) {}
    }
}
