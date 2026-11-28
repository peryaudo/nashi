// SPDX-License-Identifier: Apache-2.0

/// A scheduler that performs every action synchronously, inside the call that schedules it.
public struct ImmediateScheduler: Scheduler {
    /// The time of the immediate scheduler, which has one instant only.
    ///
    /// Every value is the same instant, so `==` and `<` (the defaults of `Strideable`, which
    /// compare the distance with zero) say that any two are equal.
    public struct SchedulerTimeType: Strideable {
        public func distance(to other: ImmediateScheduler.SchedulerTimeType) -> ImmediateScheduler.SchedulerTimeType.Stride {
            Stride(0)
        }

        public func advanced(by n: ImmediateScheduler.SchedulerTimeType.Stride) -> ImmediateScheduler.SchedulerTimeType {
            ImmediateScheduler.SchedulerTimeType()
        }

        /// The step in which the immediate scheduler counts time.
        ///
        /// `magnitude` is the whole value, sign included. The five conversions of
        /// `SchedulerTimeIntervalConvertible` give zero whatever their argument, as the simulator
        /// does, since no length of time means anything to this scheduler.
        public struct Stride: ExpressibleByFloatLiteral, Comparable, SignedNumeric, Codable, SchedulerTimeIntervalConvertible {
            public typealias FloatLiteralType = Double

            public typealias IntegerLiteralType = Int

            public typealias Magnitude = Int

            public var magnitude: Int

            private enum CodingKeys: String, CodingKey {
                case magnitude
            }

            public init(_ value: Int) {
                magnitude = value
            }

            public init(integerLiteral value: Int) {
                magnitude = value
            }

            public init(floatLiteral value: Double) {
                magnitude = Int(value)
            }

            public init?<T>(exactly source: T) where T: BinaryInteger {
                guard let value = Int(exactly: source) else { return nil }
                magnitude = value
            }

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                magnitude = try container.decode(Int.self, forKey: .magnitude)
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(magnitude, forKey: .magnitude)
            }

            public static func == (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> Bool {
                lhs.magnitude == rhs.magnitude
            }

            public static func < (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> Bool {
                lhs.magnitude < rhs.magnitude
            }

            public static func + (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> ImmediateScheduler.SchedulerTimeType.Stride {
                Stride(lhs.magnitude + rhs.magnitude)
            }

            public static func - (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> ImmediateScheduler.SchedulerTimeType.Stride {
                Stride(lhs.magnitude - rhs.magnitude)
            }

            public static func * (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> ImmediateScheduler.SchedulerTimeType.Stride {
                Stride(lhs.magnitude * rhs.magnitude)
            }

            public static func *= (lhs: inout ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) {
                lhs = lhs * rhs
            }

            public static func seconds(_ s: Int) -> ImmediateScheduler.SchedulerTimeType.Stride {
                Stride(0)
            }

            public static func seconds(_ s: Double) -> ImmediateScheduler.SchedulerTimeType.Stride {
                Stride(0)
            }

            public static func milliseconds(_ ms: Int) -> ImmediateScheduler.SchedulerTimeType.Stride {
                Stride(0)
            }

            public static func microseconds(_ us: Int) -> ImmediateScheduler.SchedulerTimeType.Stride {
                Stride(0)
            }

            public static func nanoseconds(_ ns: Int) -> ImmediateScheduler.SchedulerTimeType.Stride {
                Stride(0)
            }
        }
    }

    public typealias SchedulerOptions = Never

    nonisolated(unsafe) public static let shared = ImmediateScheduler()

    public var now: ImmediateScheduler.SchedulerTimeType {
        ImmediateScheduler.SchedulerTimeType()
    }

    public var minimumTolerance: ImmediateScheduler.SchedulerTimeType.Stride {
        ImmediateScheduler.SchedulerTimeType.Stride(0)
    }

    public func schedule(options: ImmediateScheduler.SchedulerOptions?, _ action: @escaping () -> Void) {
        action()
    }

    public func schedule(after date: ImmediateScheduler.SchedulerTimeType, tolerance: ImmediateScheduler.SchedulerTimeType.Stride, options: ImmediateScheduler.SchedulerOptions?, _ action: @escaping () -> Void) {
        action()
    }

    /// Performs the action once, at once; the action is never repeated, so the result has nothing
    /// to cancel.
    @discardableResult
    public func schedule(after date: ImmediateScheduler.SchedulerTimeType, interval: ImmediateScheduler.SchedulerTimeType.Stride, tolerance: ImmediateScheduler.SchedulerTimeType.Stride, options: ImmediateScheduler.SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        action()
        return PerformedAction()
    }

    /// What the repeating form of `schedule` returns: the action has already run its only time.
    private struct PerformedAction: Cancellable {
        func cancel() {}
    }

    private init() {}
}
