// SPDX-License-Identifier: Apache-2.0
// RunLoop as a Combine scheduler (docs/spec/Combine/FoundationIntegration.md, R1 to R24).
import Combine
import FoundationEssentials
internal import NashiRuntime

@available(iOS 13.0, *)
extension RunLoop: Scheduler {
    public struct SchedulerTimeType: Strideable, Codable, Hashable, Sendable {
        public var date: Date

        public init(_ date: Date) {
            nashiUnimplemented("RunLoop.SchedulerTimeType.init(_:)")
        }

        public func distance(to other: RunLoop.SchedulerTimeType) -> RunLoop.SchedulerTimeType.Stride {
            nashiUnimplemented("RunLoop.SchedulerTimeType.distance(to:)")
        }

        public func advanced(by n: RunLoop.SchedulerTimeType.Stride) -> RunLoop.SchedulerTimeType {
            nashiUnimplemented("RunLoop.SchedulerTimeType.advanced(by:)")
        }

        public static func == (lhs: RunLoop.SchedulerTimeType, rhs: RunLoop.SchedulerTimeType) -> Bool {
            nashiUnimplemented("RunLoop.SchedulerTimeType.==(_:_:)")
        }

        public static func < (lhs: RunLoop.SchedulerTimeType, rhs: RunLoop.SchedulerTimeType) -> Bool {
            nashiUnimplemented("RunLoop.SchedulerTimeType.<(_:_:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("RunLoop.SchedulerTimeType.hash(into:)")
        }

        public init(from decoder: any Decoder) throws {
            nashiUnimplemented("RunLoop.SchedulerTimeType.init(from:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("RunLoop.SchedulerTimeType.encode(to:)")
        }

        public struct Stride: ExpressibleByFloatLiteral, Comparable, SignedNumeric, Codable, SchedulerTimeIntervalConvertible, Sendable {
            public typealias FloatLiteralType = TimeInterval
            public typealias IntegerLiteralType = TimeInterval
            public typealias Magnitude = TimeInterval

            public var magnitude: TimeInterval

            public var timeInterval: TimeInterval {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.timeInterval")
            }

            public init(_ timeInterval: TimeInterval) {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.init(_:)")
            }

            public init?<T>(exactly source: T) where T: BinaryInteger {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.init(exactly:)")
            }

            public init(floatLiteral value: TimeInterval) {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.init(floatLiteral:)")
            }

            public init(integerLiteral value: TimeInterval) {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.init(integerLiteral:)")
            }

            public init(from decoder: any Decoder) throws {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.init(from:)")
            }

            public func encode(to encoder: any Encoder) throws {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.encode(to:)")
            }

            public static func seconds(_ s: Int) -> RunLoop.SchedulerTimeType.Stride {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.seconds(_:)")
            }

            public static func seconds(_ s: Double) -> RunLoop.SchedulerTimeType.Stride {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.seconds(_:)")
            }

            public static func milliseconds(_ ms: Int) -> RunLoop.SchedulerTimeType.Stride {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.milliseconds(_:)")
            }

            public static func microseconds(_ us: Int) -> RunLoop.SchedulerTimeType.Stride {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.microseconds(_:)")
            }

            public static func nanoseconds(_ ns: Int) -> RunLoop.SchedulerTimeType.Stride {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.nanoseconds(_:)")
            }

            public static func == (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> Bool {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.==(_:_:)")
            }

            public static func < (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> Bool {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.<(_:_:)")
            }

            public static func + (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> RunLoop.SchedulerTimeType.Stride {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.+(_:_:)")
            }

            public static func - (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> RunLoop.SchedulerTimeType.Stride {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.-(_:_:)")
            }

            public static func * (lhs: RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) -> RunLoop.SchedulerTimeType.Stride {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.*(_:_:)")
            }

            public static func += (lhs: inout RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.+=(_:_:)")
            }

            public static func -= (lhs: inout RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.-=(_:_:)")
            }

            public static func *= (lhs: inout RunLoop.SchedulerTimeType.Stride, rhs: RunLoop.SchedulerTimeType.Stride) {
                nashiUnimplemented("RunLoop.SchedulerTimeType.Stride.*=(_:_:)")
            }
        }
    }

    public struct SchedulerOptions: Sendable {}

    public var now: RunLoop.SchedulerTimeType {
        nashiUnimplemented("RunLoop.now")
    }

    public var minimumTolerance: RunLoop.SchedulerTimeType.Stride {
        nashiUnimplemented("RunLoop.minimumTolerance")
    }

    public func schedule(options: RunLoop.SchedulerOptions?, _ action: @escaping () -> Void) {
        nashiUnimplemented("RunLoop.schedule(options:_:)")
    }

    public func schedule(after date: RunLoop.SchedulerTimeType, tolerance: RunLoop.SchedulerTimeType.Stride, options: RunLoop.SchedulerOptions?, _ action: @escaping () -> Void) {
        nashiUnimplemented("RunLoop.schedule(after:tolerance:options:_:)")
    }

    public func schedule(after date: RunLoop.SchedulerTimeType, interval: RunLoop.SchedulerTimeType.Stride, tolerance: RunLoop.SchedulerTimeType.Stride, options: RunLoop.SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        nashiUnimplemented("RunLoop.schedule(after:interval:tolerance:options:_:)")
    }
}
