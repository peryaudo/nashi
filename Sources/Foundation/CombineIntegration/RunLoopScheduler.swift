// SPDX-License-Identifier: Apache-2.0
// RunLoop as a Combine scheduler (docs/spec/Combine/FoundationIntegration.md, R1 to R24).
import Combine
import FoundationEssentials
internal import NashiRuntime

@available(iOS 13.0, *)
extension RunLoop: Scheduler {
    public struct SchedulerTimeType: Strideable, Codable, Hashable, Sendable {
        private enum CodingKeys: String, CodingKey { case date }

        public var date: Date

        public init(_ date: Date) {
            self.date = date
        }

        public func distance(to other: RunLoop.SchedulerTimeType) -> RunLoop.SchedulerTimeType.Stride {
            Stride(other.date.timeIntervalSince(date))
        }

        public func advanced(by n: RunLoop.SchedulerTimeType.Stride) -> RunLoop.SchedulerTimeType {
            Self(date.addingTimeInterval(n.timeInterval))
        }

        public static func == (lhs: RunLoop.SchedulerTimeType, rhs: RunLoop.SchedulerTimeType) -> Bool {
            lhs.date == rhs.date
        }

        public static func < (lhs: RunLoop.SchedulerTimeType, rhs: RunLoop.SchedulerTimeType) -> Bool {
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

            public static func seconds(_ s: Int) -> RunLoop.SchedulerTimeType.Stride {
                Self(TimeInterval(s))
            }

            public static func seconds(_ s: Double) -> RunLoop.SchedulerTimeType.Stride {
                Self(s)
            }

            public static func milliseconds(_ ms: Int) -> RunLoop.SchedulerTimeType.Stride {
                Self(TimeInterval(ms) / 1e3)
            }

            public static func microseconds(_ us: Int) -> RunLoop.SchedulerTimeType.Stride {
                Self(TimeInterval(us) / 1e6)
            }

            public static func nanoseconds(_ ns: Int) -> RunLoop.SchedulerTimeType.Stride {
                Self(TimeInterval(ns) / 1e9)
            }

            public static func == (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> Bool {
                lhs.magnitude == rhs.magnitude
            }

            public static func < (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> Bool {
                lhs.magnitude < rhs.magnitude
            }

            public static func + (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> RunLoop.SchedulerTimeType.Stride {
                Self(lhs.magnitude + rhs.magnitude)
            }

            public static func - (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> RunLoop.SchedulerTimeType.Stride {
                Self(lhs.magnitude - rhs.magnitude)
            }

            public static func * (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> RunLoop.SchedulerTimeType.Stride {
                Self(lhs.magnitude * rhs.magnitude)
            }

            public static func += (lhs: inout RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) {
                lhs = lhs + rhs
            }

            public static func -= (lhs: inout RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) {
                lhs = lhs - rhs
            }

            public static func *= (lhs: inout RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) {
                lhs = lhs * rhs
            }
        }
    }

    public struct SchedulerOptions: Sendable {}

    public var now: RunLoop.SchedulerTimeType {
        Self.SchedulerTimeType(integrationDateNow())
    }

    public var minimumTolerance: RunLoop.SchedulerTimeType.Stride {
        .zero
    }

    public func schedule(options: RunLoop.SchedulerOptions?, _ action: @escaping () -> Void) {
        perform(inModes: [.default]) { [work = IntegrationAction(action)] in work.call() }
    }

    public func schedule(after date: RunLoop.SchedulerTimeType, tolerance: RunLoop.SchedulerTimeType.Stride, options: RunLoop.SchedulerOptions?, _ action: @escaping () -> Void) {
        let timer = Timer(fire: date.date, interval: 0, repeats: false) { [work = IntegrationAction(action)] _ in work.call() }
        timer.tolerance = tolerance.timeInterval
        add(timer, forMode: .default)
    }

    public func schedule(after date: RunLoop.SchedulerTimeType, interval: RunLoop.SchedulerTimeType.Stride, tolerance: RunLoop.SchedulerTimeType.Stride, options: RunLoop.SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        let timer = Timer(fire: date.date, interval: interval.timeInterval, repeats: true) { [work = IntegrationAction(action)] _ in work.call() }
        timer.tolerance = tolerance.timeInterval
        add(timer, forMode: .default)
        return AnyCancellable { timer.invalidate() }
    }
}

internal func integrationDateNow() -> Date {
    Date(timeIntervalSinceReferenceDate: RunLoopClock.now().seconds)
}

internal final class IntegrationAction: @unchecked Sendable {
    private let action: () -> Void

    init(_ action: @escaping () -> Void) {
        self.action = action
    }

    func call() {
        action()
    }
}
