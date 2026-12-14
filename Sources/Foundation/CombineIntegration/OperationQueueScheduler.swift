// SPDX-License-Identifier: Apache-2.0
// OperationQueue as a Combine scheduler (docs/spec/Combine/FoundationIntegration.md, Q1 to Q12).
import Combine
import FoundationEssentials
internal import NashiRuntime

@available(iOS 13.0, *)
extension OperationQueue: Scheduler {
    public struct SchedulerTimeType: Strideable, Codable, Hashable, Sendable {
        public var date: Date

        public init(_ date: Date) {
            nashiUnimplemented("OperationQueue.SchedulerTimeType.init(_:)")
        }

        public func distance(to other: OperationQueue.SchedulerTimeType) -> OperationQueue.SchedulerTimeType.Stride {
            nashiUnimplemented("OperationQueue.SchedulerTimeType.distance(to:)")
        }

        public func advanced(by n: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType {
            nashiUnimplemented("OperationQueue.SchedulerTimeType.advanced(by:)")
        }

        public static func == (lhs: OperationQueue.SchedulerTimeType, rhs: OperationQueue.SchedulerTimeType) -> Bool {
            nashiUnimplemented("OperationQueue.SchedulerTimeType.==(_:_:)")
        }

        public static func < (lhs: OperationQueue.SchedulerTimeType, rhs: OperationQueue.SchedulerTimeType) -> Bool {
            nashiUnimplemented("OperationQueue.SchedulerTimeType.<(_:_:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("OperationQueue.SchedulerTimeType.hash(into:)")
        }

        public init(from decoder: any Decoder) throws {
            nashiUnimplemented("OperationQueue.SchedulerTimeType.init(from:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("OperationQueue.SchedulerTimeType.encode(to:)")
        }

        public struct Stride: ExpressibleByFloatLiteral, Comparable, SignedNumeric, Codable, SchedulerTimeIntervalConvertible, Sendable {
            public typealias FloatLiteralType = TimeInterval
            public typealias IntegerLiteralType = TimeInterval
            public typealias Magnitude = TimeInterval

            public var magnitude: TimeInterval

            public var timeInterval: TimeInterval {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.timeInterval")
            }

            public init(_ timeInterval: TimeInterval) {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.init(_:)")
            }

            public init?<T>(exactly source: T) where T: BinaryInteger {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.init(exactly:)")
            }

            public init(floatLiteral value: TimeInterval) {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.init(floatLiteral:)")
            }

            public init(integerLiteral value: TimeInterval) {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.init(integerLiteral:)")
            }

            public init(from decoder: any Decoder) throws {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.init(from:)")
            }

            public func encode(to encoder: any Encoder) throws {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.encode(to:)")
            }

            public static func seconds(_ s: Int) -> OperationQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.seconds(_:)")
            }

            public static func seconds(_ s: Double) -> OperationQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.seconds(_:)")
            }

            public static func milliseconds(_ ms: Int) -> OperationQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.milliseconds(_:)")
            }

            public static func microseconds(_ us: Int) -> OperationQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.microseconds(_:)")
            }

            public static func nanoseconds(_ ns: Int) -> OperationQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.nanoseconds(_:)")
            }

            public static func == (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> Bool {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.==(_:_:)")
            }

            public static func < (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> Bool {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.<(_:_:)")
            }

            public static func + (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.+(_:_:)")
            }

            public static func - (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.-(_:_:)")
            }

            public static func * (lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.*(_:_:)")
            }

            public static func += (lhs: inout OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.+=(_:_:)")
            }

            public static func -= (lhs: inout OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.-=(_:_:)")
            }

            public static func *= (lhs: inout OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) {
                nashiUnimplemented("OperationQueue.SchedulerTimeType.Stride.*=(_:_:)")
            }
        }
    }

    public struct SchedulerOptions: Sendable {}

    public var now: OperationQueue.SchedulerTimeType {
        nashiUnimplemented("OperationQueue.now")
    }

    public var minimumTolerance: OperationQueue.SchedulerTimeType.Stride {
        nashiUnimplemented("OperationQueue.minimumTolerance")
    }

    public func schedule(options: OperationQueue.SchedulerOptions?, _ action: @escaping () -> Void) {
        nashiUnimplemented("OperationQueue.schedule(options:_:)")
    }

    public func schedule(after date: OperationQueue.SchedulerTimeType, tolerance: OperationQueue.SchedulerTimeType.Stride, options: OperationQueue.SchedulerOptions?, _ action: @escaping () -> Void) {
        nashiUnimplemented("OperationQueue.schedule(after:tolerance:options:_:)")
    }

    public func schedule(after date: OperationQueue.SchedulerTimeType, interval: OperationQueue.SchedulerTimeType.Stride, tolerance: OperationQueue.SchedulerTimeType.Stride, options: OperationQueue.SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        nashiUnimplemented("OperationQueue.schedule(after:interval:tolerance:options:_:)")
    }
}
