// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Subscribers {
    /// A number of elements a subscriber asks a publisher for.
    @frozen public struct Demand: Equatable, Comparable, Hashable, Codable, CustomStringConvertible, Sendable, BitwiseCopyable {
        public static let unlimited: Subscribers.Demand = { nashiUnimplemented("Subscribers.Demand.unlimited") }()

        public static let none: Subscribers.Demand = { nashiUnimplemented("Subscribers.Demand.none") }()

        public static func max(_ value: Int) -> Subscribers.Demand {
            nashiUnimplemented("Subscribers.Demand.max(_:)")
        }

        public var max: Int? {
            nashiUnimplemented("Subscribers.Demand.max")
        }

        public var description: String {
            nashiUnimplemented("Subscribers.Demand.description")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("Subscribers.Demand.hash(into:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("Subscribers.Demand.encode(to:)")
        }

        public init(from decoder: any Decoder) throws {
            nashiUnimplemented("Subscribers.Demand.init(from:)")
        }

        public static func + (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Subscribers.Demand {
            nashiUnimplemented("Subscribers.Demand.+(_:_:)")
        }

        public static func += (lhs: inout Subscribers.Demand, rhs: Subscribers.Demand) {
            nashiUnimplemented("Subscribers.Demand.+=(_:_:)")
        }

        public static func + (lhs: Subscribers.Demand, rhs: Int) -> Subscribers.Demand {
            nashiUnimplemented("Subscribers.Demand.+(_:_:)")
        }

        public static func += (lhs: inout Subscribers.Demand, rhs: Int) {
            nashiUnimplemented("Subscribers.Demand.+=(_:_:)")
        }

        public static func * (lhs: Subscribers.Demand, rhs: Int) -> Subscribers.Demand {
            nashiUnimplemented("Subscribers.Demand.*(_:_:)")
        }

        public static func *= (lhs: inout Subscribers.Demand, rhs: Int) {
            nashiUnimplemented("Subscribers.Demand.*=(_:_:)")
        }

        public static func - (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Subscribers.Demand {
            nashiUnimplemented("Subscribers.Demand.-(_:_:)")
        }

        public static func -= (lhs: inout Subscribers.Demand, rhs: Subscribers.Demand) {
            nashiUnimplemented("Subscribers.Demand.-=(_:_:)")
        }

        public static func - (lhs: Subscribers.Demand, rhs: Int) -> Subscribers.Demand {
            nashiUnimplemented("Subscribers.Demand.-(_:_:)")
        }

        public static func -= (lhs: inout Subscribers.Demand, rhs: Int) {
            nashiUnimplemented("Subscribers.Demand.-=(_:_:)")
        }

        public static func > (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            nashiUnimplemented("Subscribers.Demand.>(_:_:)")
        }

        public static func > (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.>(_:_:)")
        }

        public static func >= (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            nashiUnimplemented("Subscribers.Demand.>=(_:_:)")
        }

        public static func >= (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.>=(_:_:)")
        }

        public static func < (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            nashiUnimplemented("Subscribers.Demand.<(_:_:)")
        }

        public static func < (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.<(_:_:)")
        }

        public static func <= (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            nashiUnimplemented("Subscribers.Demand.<=(_:_:)")
        }

        public static func <= (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.<=(_:_:)")
        }

        public static func < (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.<(_:_:)")
        }

        public static func <= (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.<=(_:_:)")
        }

        public static func >= (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.>=(_:_:)")
        }

        public static func > (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.>(_:_:)")
        }

        public static func == (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            nashiUnimplemented("Subscribers.Demand.==(_:_:)")
        }

        public static func == (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.==(_:_:)")
        }

        public static func != (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            nashiUnimplemented("Subscribers.Demand.!=(_:_:)")
        }

        public static func != (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.!=(_:_:)")
        }

        public static func == (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            nashiUnimplemented("Subscribers.Demand.==(_:_:)")
        }
    }
}
