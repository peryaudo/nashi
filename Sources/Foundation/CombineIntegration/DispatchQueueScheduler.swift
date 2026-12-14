// SPDX-License-Identifier: Apache-2.0
// DispatchQueue as a Combine scheduler (docs/spec/Combine/FoundationIntegration.md, D1 to D20).
import Combine
import Dispatch
internal import NashiRuntime

@available(iOS 13.0, *)
extension DispatchQueue: Scheduler {
    public struct SchedulerTimeType: Strideable, Codable, Hashable, @unchecked Sendable {
        public var dispatchTime: DispatchTime

        public init(_ time: DispatchTime) {
            nashiUnimplemented("DispatchQueue.SchedulerTimeType.init(_:)")
        }

        public func distance(to other: DispatchQueue.SchedulerTimeType) -> DispatchQueue.SchedulerTimeType.Stride {
            nashiUnimplemented("DispatchQueue.SchedulerTimeType.distance(to:)")
        }

        public func advanced(by n: DispatchQueue.SchedulerTimeType.Stride) -> DispatchQueue.SchedulerTimeType {
            nashiUnimplemented("DispatchQueue.SchedulerTimeType.advanced(by:)")
        }

        public static func == (lhs: DispatchQueue.SchedulerTimeType, rhs: DispatchQueue.SchedulerTimeType) -> Bool {
            nashiUnimplemented("DispatchQueue.SchedulerTimeType.==(_:_:)")
        }

        public static func < (lhs: DispatchQueue.SchedulerTimeType, rhs: DispatchQueue.SchedulerTimeType) -> Bool {
            nashiUnimplemented("DispatchQueue.SchedulerTimeType.<(_:_:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("DispatchQueue.SchedulerTimeType.hash(into:)")
        }

        public init(from decoder: any Decoder) throws {
            nashiUnimplemented("DispatchQueue.SchedulerTimeType.init(from:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("DispatchQueue.SchedulerTimeType.encode(to:)")
        }

        public struct Stride: ExpressibleByFloatLiteral, Comparable, SignedNumeric, Hashable, Codable, SchedulerTimeIntervalConvertible, Sendable {
            public typealias FloatLiteralType = Double
            public typealias IntegerLiteralType = Int
            public typealias Magnitude = Int

            public var magnitude: Int

            public var timeInterval: DispatchTimeInterval {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.timeInterval")
            }

            public init(_ timeInterval: DispatchTimeInterval) {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.init(_:)")
            }

            public init?<T>(exactly source: T) where T: BinaryInteger {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.init(exactly:)")
            }

            public init(floatLiteral value: Double) {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.init(floatLiteral:)")
            }

            public init(integerLiteral value: Int) {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.init(integerLiteral:)")
            }

            public init(from decoder: any Decoder) throws {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.init(from:)")
            }

            public func encode(to encoder: any Encoder) throws {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.encode(to:)")
            }

            public static func seconds(_ s: Int) -> DispatchQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.seconds(_:)")
            }

            public static func seconds(_ s: Double) -> DispatchQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.seconds(_:)")
            }

            public static func milliseconds(_ ms: Int) -> DispatchQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.milliseconds(_:)")
            }

            public static func microseconds(_ us: Int) -> DispatchQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.microseconds(_:)")
            }

            public static func nanoseconds(_ ns: Int) -> DispatchQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.nanoseconds(_:)")
            }

            public func hash(into hasher: inout Hasher) {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.hash(into:)")
            }

            public static func == (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> Bool {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.==(_:_:)")
            }

            public static func < (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> Bool {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.<(_:_:)")
            }

            public static func + (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> DispatchQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.+(_:_:)")
            }

            public static func - (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> DispatchQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.-(_:_:)")
            }

            public static func * (lhs: DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) -> DispatchQueue.SchedulerTimeType.Stride {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.*(_:_:)")
            }

            public static func += (lhs: inout DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.+=(_:_:)")
            }

            public static func -= (lhs: inout DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.-=(_:_:)")
            }

            public static func *= (lhs: inout DispatchQueue.SchedulerTimeType.Stride, rhs: DispatchQueue.SchedulerTimeType.Stride) {
                nashiUnimplemented("DispatchQueue.SchedulerTimeType.Stride.*=(_:_:)")
            }
        }
    }

    public struct SchedulerOptions: @unchecked Sendable {
        public var qos: DispatchQoS
        public var flags: DispatchWorkItemFlags
        public var group: DispatchGroup?

        public init(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], group: DispatchGroup? = nil) {
            nashiUnimplemented("DispatchQueue.SchedulerOptions.init(qos:flags:group:)")
        }
    }

    public var now: DispatchQueue.SchedulerTimeType {
        nashiUnimplemented("DispatchQueue.now")
    }

    public var minimumTolerance: DispatchQueue.SchedulerTimeType.Stride {
        nashiUnimplemented("DispatchQueue.minimumTolerance")
    }

    public func schedule(options: DispatchQueue.SchedulerOptions?, _ action: @escaping () -> Void) {
        nashiUnimplemented("DispatchQueue.schedule(options:_:)")
    }

    public func schedule(after date: DispatchQueue.SchedulerTimeType, tolerance: DispatchQueue.SchedulerTimeType.Stride, options: DispatchQueue.SchedulerOptions?, _ action: @escaping () -> Void) {
        nashiUnimplemented("DispatchQueue.schedule(after:tolerance:options:_:)")
    }

    public func schedule(after date: DispatchQueue.SchedulerTimeType, interval: DispatchQueue.SchedulerTimeType.Stride, tolerance: DispatchQueue.SchedulerTimeType.Stride, options: DispatchQueue.SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        nashiUnimplemented("DispatchQueue.schedule(after:interval:tolerance:options:_:)")
    }
}
