// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A scheduler that performs every action synchronously, inside the call that schedules it.
public struct ImmediateScheduler: Scheduler {
    /// The time of the immediate scheduler, which has one instant only.
    public struct SchedulerTimeType: Strideable {
        public func distance(to other: ImmediateScheduler.SchedulerTimeType) -> ImmediateScheduler.SchedulerTimeType.Stride {
            nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.distance(to:)")
        }

        public func advanced(by n: ImmediateScheduler.SchedulerTimeType.Stride) -> ImmediateScheduler.SchedulerTimeType {
            nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.advanced(by:)")
        }

        /// The step in which the immediate scheduler counts time.
        public struct Stride: ExpressibleByFloatLiteral, Comparable, SignedNumeric, Codable, SchedulerTimeIntervalConvertible {
            public typealias FloatLiteralType = Double

            public typealias IntegerLiteralType = Int

            public typealias Magnitude = Int

            public var magnitude: Int

            public init(_ value: Int) {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.init(_:)")
            }

            public init(integerLiteral value: Int) {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.init(integerLiteral:)")
            }

            public init(floatLiteral value: Double) {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.init(floatLiteral:)")
            }

            public init?<T>(exactly source: T) where T: BinaryInteger {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.init(exactly:)")
            }

            public init(from decoder: any Decoder) throws {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.init(from:)")
            }

            public func encode(to encoder: any Encoder) throws {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.encode(to:)")
            }

            public static func == (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> Bool {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.==(_:_:)")
            }

            public static func < (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> Bool {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.<(_:_:)")
            }

            public static func + (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> ImmediateScheduler.SchedulerTimeType.Stride {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.+(_:_:)")
            }

            public static func - (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> ImmediateScheduler.SchedulerTimeType.Stride {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.-(_:_:)")
            }

            public static func * (lhs: ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) -> ImmediateScheduler.SchedulerTimeType.Stride {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.*(_:_:)")
            }

            public static func *= (lhs: inout ImmediateScheduler.SchedulerTimeType.Stride, rhs: ImmediateScheduler.SchedulerTimeType.Stride) {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.*=(_:_:)")
            }

            public static func seconds(_ s: Int) -> ImmediateScheduler.SchedulerTimeType.Stride {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.seconds(_:)")
            }

            public static func seconds(_ s: Double) -> ImmediateScheduler.SchedulerTimeType.Stride {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.seconds(_:)")
            }

            public static func milliseconds(_ ms: Int) -> ImmediateScheduler.SchedulerTimeType.Stride {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.milliseconds(_:)")
            }

            public static func microseconds(_ us: Int) -> ImmediateScheduler.SchedulerTimeType.Stride {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.microseconds(_:)")
            }

            public static func nanoseconds(_ ns: Int) -> ImmediateScheduler.SchedulerTimeType.Stride {
                nashiUnimplemented("ImmediateScheduler.SchedulerTimeType.Stride.nanoseconds(_:)")
            }
        }
    }

    public typealias SchedulerOptions = Never

    nonisolated(unsafe) public static let shared: ImmediateScheduler = { nashiUnimplemented("ImmediateScheduler.shared") }()

    public var now: ImmediateScheduler.SchedulerTimeType {
        nashiUnimplemented("ImmediateScheduler.now")
    }

    public var minimumTolerance: ImmediateScheduler.SchedulerTimeType.Stride {
        nashiUnimplemented("ImmediateScheduler.minimumTolerance")
    }

    public func schedule(options: ImmediateScheduler.SchedulerOptions?, _ action: @escaping () -> Void) {
        nashiUnimplemented("ImmediateScheduler.schedule(options:_:)")
    }

    public func schedule(after date: ImmediateScheduler.SchedulerTimeType, tolerance: ImmediateScheduler.SchedulerTimeType.Stride, options: ImmediateScheduler.SchedulerOptions?, _ action: @escaping () -> Void) {
        nashiUnimplemented("ImmediateScheduler.schedule(after:tolerance:options:_:)")
    }

    @discardableResult
    public func schedule(after date: ImmediateScheduler.SchedulerTimeType, interval: ImmediateScheduler.SchedulerTimeType.Stride, tolerance: ImmediateScheduler.SchedulerTimeType.Stride, options: ImmediateScheduler.SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        nashiUnimplemented("ImmediateScheduler.schedule(after:interval:tolerance:options:_:)")
    }
}
