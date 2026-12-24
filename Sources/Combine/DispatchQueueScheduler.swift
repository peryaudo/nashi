// SPDX-License-Identifier: Apache-2.0
// DispatchQueue as a Combine scheduler (docs/spec/Combine/FoundationIntegration.md, D1 to D20).
import Dispatch
import NashiRuntime

@available(iOS 13.0, *)
extension DispatchQueue: Scheduler {
    public struct SchedulerTimeType: Strideable, Codable, Hashable, @unchecked Sendable {
        public var dispatchTime: DispatchTime

        public init(_ time: DispatchTime) {
            dispatchTime = time
        }

        public func distance(to other: DispatchQueue.SchedulerTimeType) -> DispatchQueue.SchedulerTimeType.Stride {
            let start = dispatchTime.uptimeNanoseconds
            let end = other.dispatchTime.uptimeNanoseconds
            if end >= start { return .nanoseconds(Int(clamping: end - start)) }
            let distance = start - end
            return .nanoseconds(distance > UInt64(Int.max) ? Int.min : -Int(distance))
        }

        public func advanced(by n: DispatchQueue.SchedulerTimeType.Stride) -> DispatchQueue.SchedulerTimeType {
            Self(dispatchTime + n.timeInterval)
        }

        public static func == (lhs: DispatchQueue.SchedulerTimeType, rhs: DispatchQueue.SchedulerTimeType) -> Bool {
            lhs.dispatchTime == rhs.dispatchTime
        }

        public static func < (lhs: DispatchQueue.SchedulerTimeType, rhs: DispatchQueue.SchedulerTimeType) -> Bool {
            lhs.dispatchTime < rhs.dispatchTime
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(dispatchTime.rawValue)
        }

        public init(from decoder: any Decoder) throws {
            dispatchTime = DispatchTime(uptimeNanoseconds: try decoder.singleValueContainer().decode(UInt64.self))
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(dispatchTime.uptimeNanoseconds)
        }

        public struct Stride: ExpressibleByFloatLiteral, Comparable, SignedNumeric, Hashable, Codable, SchedulerTimeIntervalConvertible {
            public typealias FloatLiteralType = Double
            public typealias IntegerLiteralType = Int
            public typealias Magnitude = Int

            private enum CodingKeys: String, CodingKey { case nanoseconds = "_nanoseconds" }

            public var magnitude: Int

            private init(nanoseconds: Int) {
                magnitude = nanoseconds
            }

            private static func scaled(_ value: Int, by scale: Int) -> Self {
                let (result, overflow) = value.multipliedReportingOverflow(by: scale)
                return .nanoseconds(overflow ? (value < 0 ? Int.min : Int.max) : result)
            }

            private static func fromNanoseconds(_ value: Double) -> Self {
                guard value > Double(Int.min) else { return .nanoseconds(Int.min) }
                guard value < Double(Int.max) else { return .nanoseconds(Int.max) }
                return .nanoseconds(Int(value))
            }

            public var timeInterval: DispatchTimeInterval {
                .nanoseconds(magnitude)
            }

            public init(_ timeInterval: DispatchTimeInterval) {
                switch timeInterval {
                case .seconds(let s): self = .seconds(s)
                case .milliseconds(let ms): self = .milliseconds(ms)
                case .microseconds(let us): self = .microseconds(us)
                case .nanoseconds(let ns): self = .nanoseconds(ns)
                case .never: self = .nanoseconds(Int.max)
                @unknown default: nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.init(_:)")
                }
            }

            public init?<T>(exactly source: T) where T: BinaryInteger {
                guard let seconds = Int(exactly: source) else { return nil }
                let (nanoseconds, overflow) = seconds.multipliedReportingOverflow(by: 1_000_000_000)
                guard !overflow else { return nil }
                self = .nanoseconds(nanoseconds)
            }

            public init(floatLiteral value: Double) {
                self = .seconds(value)
            }

            public init(integerLiteral value: Int) {
                self = .seconds(value)
            }

            public init(from decoder: any Decoder) throws {
                magnitude = try decoder.container(keyedBy: CodingKeys.self).decode(Int.self, forKey: .nanoseconds)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(magnitude, forKey: .nanoseconds)
            }

            public static func seconds(_ s: Int) -> DispatchQueue.SchedulerTimeType.Stride {
                Self.scaled(s, by: 1_000_000_000)
            }

            public static func seconds(_ s: Double) -> DispatchQueue.SchedulerTimeType.Stride {
                Self.fromNanoseconds(s * 1e9)
            }

            public static func milliseconds(_ ms: Int) -> DispatchQueue.SchedulerTimeType.Stride {
                Self.scaled(ms, by: 1_000_000)
            }

            public static func microseconds(_ us: Int) -> DispatchQueue.SchedulerTimeType.Stride {
                Self.scaled(us, by: 1_000)
            }

            public static func nanoseconds(_ ns: Int) -> DispatchQueue.SchedulerTimeType.Stride {
                Self(nanoseconds: ns)
            }

            public func hash(into hasher: inout Hasher) {
                hasher.combine(magnitude)
            }

            public static func == (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> Bool {
                lhs.magnitude == rhs.magnitude
            }

            public static func < (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> Bool {
                lhs.magnitude < rhs.magnitude
            }

            public static func + (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> DispatchQueue.SchedulerTimeType.Stride {
                .nanoseconds(lhs.magnitude + rhs.magnitude)
            }

            public static func - (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> DispatchQueue.SchedulerTimeType.Stride {
                .nanoseconds(lhs.magnitude - rhs.magnitude)
            }

            public static func * (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> DispatchQueue.SchedulerTimeType.Stride {
                Self.fromNanoseconds(Double(lhs.magnitude) * Double(rhs.magnitude) / 1e9)
            }

            public static func += (lhs: inout DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) {
                lhs = lhs + rhs
            }

            public static func -= (lhs: inout DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) {
                lhs = lhs - rhs
            }

            public static func *= (lhs: inout DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) {
                lhs = lhs * rhs
            }
        }
    }

    public struct SchedulerOptions: @unchecked Sendable {
        public var qos: DispatchQoS
        public var flags: DispatchWorkItemFlags
        public var group: DispatchGroup?

        public init(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], group: DispatchGroup? = nil) {
            self.qos = qos
            self.flags = flags
            self.group = group
        }
    }

    public var now: DispatchQueue.SchedulerTimeType {
        if let clock = SessionClock.shared {
            return SchedulerTimeType(DispatchTime(uptimeNanoseconds: clock.dispatchUptimeNanoseconds))
        }
        return SchedulerTimeType(.now())
    }

    public var minimumTolerance: DispatchQueue.SchedulerTimeType.Stride {
        .zero
    }

    public func schedule(options: DispatchQueue.SchedulerOptions?, _ action: @escaping () -> Void) {
        async(group: options?.group, qos: options?.qos ?? .unspecified, flags: options?.flags ?? [],
              execute: DispatchSchedulerAction(action).call)
    }

    public func schedule(after date: DispatchQueue.SchedulerTimeType, tolerance: DispatchQueue.SchedulerTimeType.Stride, options: DispatchQueue.SchedulerOptions?, _ action: @escaping () -> Void) {
        let call = DispatchSchedulerAction(action)
        if let clock = SessionClock.shared {
            clock.schedule(after: clock.nanoseconds(until: date.dispatchTime)) { [self] in
                async(qos: options?.qos ?? .unspecified, flags: options?.flags ?? [], execute: call.call)
            }
            return
        }
        asyncAfter(deadline: date.dispatchTime, qos: options?.qos ?? .unspecified, flags: options?.flags ?? [],
                   execute: call.call)
    }

    public func schedule(after date: DispatchQueue.SchedulerTimeType, interval: DispatchQueue.SchedulerTimeType.Stride, tolerance: DispatchQueue.SchedulerTimeType.Stride, options: DispatchQueue.SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        precondition(interval.magnitude >= 0, "A repeating DispatchQueue interval must be nonnegative")
        if let clock = SessionClock.shared {
            let call = DispatchSchedulerAction(action)
            let repeating = clock.repeating(after: clock.nanoseconds(until: date.dispatchTime),
                                            every: Int64(max(1, interval.magnitude))) { [self] in
                async(qos: options?.qos ?? .unspecified, flags: options?.flags ?? [], execute: call.call)
            }
            return AnyCancellable { repeating.cancel() }
        }
        let source = DispatchSource.makeTimerSource(queue: self)
        source.schedule(deadline: date.dispatchTime, repeating: .nanoseconds(max(1, interval.magnitude)),
                        leeway: .nanoseconds(max(0, tolerance.magnitude)))
        source.setEventHandler(qos: options?.qos ?? .unspecified, flags: options?.flags ?? [],
                               handler: DispatchSchedulerAction(action).call)
        source.resume()
        return AnyCancellable { source.cancel() }
    }
}

private struct DispatchSchedulerAction: @unchecked Sendable {
    private let action: () -> Void

    init(_ action: @escaping () -> Void) {
        self.action = action
    }

    func call() {
        action()
    }
}
