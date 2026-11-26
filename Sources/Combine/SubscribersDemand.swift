// SPDX-License-Identifier: Apache-2.0

extension Subscribers {
    /// A number of elements a subscriber asks a publisher for.
    @frozen public struct Demand: Equatable, Comparable, Hashable, Codable, CustomStringConvertible, Sendable, BitwiseCopyable {
        /// The count, or `Demand.unlimitedRawValue`, which is one above every count.
        private let rawValue: UInt

        private static let unlimitedRawValue = UInt(Int.max) + 1

        private init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public static let unlimited = Subscribers.Demand(rawValue: unlimitedRawValue)

        public static let none = Subscribers.Demand.max(0)

        public static func max(_ value: Int) -> Subscribers.Demand {
            precondition(value >= 0, "Subscribers.Demand.max(_:) requires a count of zero or more")
            return Subscribers.Demand(rawValue: UInt(value))
        }

        public var max: Int? {
            isUnlimited ? nil : Int(rawValue)
        }

        private var isUnlimited: Bool {
            rawValue == Subscribers.Demand.unlimitedRawValue
        }

        /// A finite demand of `count`, or `unlimited` when the count overflowed; a count below zero
        /// is a fatal error, as the simulator ends the process there.
        private static func finite(_ count: Int, overflow: Bool) -> Subscribers.Demand {
            if overflow { return .unlimited }
            precondition(count >= 0, "Subscribers.Demand cannot be negative")
            return Subscribers.Demand(rawValue: UInt(count))
        }

        public var description: String {
            isUnlimited ? "unlimited" : "max(\(rawValue))"
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(rawValue)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let value = try container.decode(UInt.self)
            guard value <= Subscribers.Demand.unlimitedRawValue else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "A demand is at most \(Subscribers.Demand.unlimitedRawValue)")
            }
            self.init(rawValue: value)
        }

        public static func + (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Subscribers.Demand {
            if lhs.isUnlimited || rhs.isUnlimited { return .unlimited }
            let sum = Int(lhs.rawValue).addingReportingOverflow(Int(rhs.rawValue))
            return finite(sum.partialValue, overflow: sum.overflow)
        }

        public static func += (lhs: inout Subscribers.Demand, rhs: Subscribers.Demand) {
            lhs = lhs + rhs
        }

        public static func + (lhs: Subscribers.Demand, rhs: Int) -> Subscribers.Demand {
            if lhs.isUnlimited { return .unlimited }
            let sum = Int(lhs.rawValue).addingReportingOverflow(rhs)
            return finite(sum.partialValue, overflow: sum.overflow)
        }

        public static func += (lhs: inout Subscribers.Demand, rhs: Int) {
            lhs = lhs + rhs
        }

        public static func * (lhs: Subscribers.Demand, rhs: Int) -> Subscribers.Demand {
            if lhs.isUnlimited { return .unlimited }
            precondition(rhs >= 0 || lhs.rawValue == 0, "Subscribers.Demand cannot be negative")
            let product = Int(lhs.rawValue).multipliedReportingOverflow(by: rhs)
            return finite(product.partialValue, overflow: product.overflow)
        }

        public static func *= (lhs: inout Subscribers.Demand, rhs: Int) {
            lhs = lhs * rhs
        }

        public static func - (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Subscribers.Demand {
            if lhs.isUnlimited { return .unlimited }
            if rhs.isUnlimited { return .none }
            return finite(Int(lhs.rawValue) - Int(rhs.rawValue), overflow: false)
        }

        public static func -= (lhs: inout Subscribers.Demand, rhs: Subscribers.Demand) {
            lhs = lhs - rhs
        }

        public static func - (lhs: Subscribers.Demand, rhs: Int) -> Subscribers.Demand {
            if lhs.isUnlimited { return .unlimited }
            let difference = Int(lhs.rawValue).subtractingReportingOverflow(rhs)
            return finite(difference.partialValue, overflow: difference.overflow)
        }

        public static func -= (lhs: inout Subscribers.Demand, rhs: Int) {
            lhs = lhs - rhs
        }

        public static func > (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            lhs.isUnlimited || Int(lhs.rawValue) > rhs
        }

        public static func > (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            !rhs.isUnlimited && lhs > Int(rhs.rawValue)
        }

        public static func >= (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            lhs.isUnlimited || Int(lhs.rawValue) >= rhs
        }

        public static func >= (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            !rhs.isUnlimited && lhs >= Int(rhs.rawValue)
        }

        public static func < (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            !lhs.isUnlimited && Int(lhs.rawValue) < rhs
        }

        public static func < (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            rhs.isUnlimited || lhs < Int(rhs.rawValue)
        }

        public static func <= (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            !lhs.isUnlimited && Int(lhs.rawValue) <= rhs
        }

        public static func <= (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            rhs.isUnlimited || lhs <= Int(rhs.rawValue)
        }

        public static func < (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            lhs.rawValue < rhs.rawValue
        }

        public static func <= (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            lhs.rawValue <= rhs.rawValue
        }

        public static func >= (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            lhs.rawValue >= rhs.rawValue
        }

        public static func > (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            lhs.rawValue > rhs.rawValue
        }

        public static func == (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            !lhs.isUnlimited && Int(lhs.rawValue) == rhs
        }

        public static func == (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            !rhs.isUnlimited && lhs == Int(rhs.rawValue)
        }

        public static func != (lhs: Subscribers.Demand, rhs: Int) -> Bool {
            !(lhs == rhs)
        }

        public static func != (lhs: Int, rhs: Subscribers.Demand) -> Bool {
            !(lhs == rhs)
        }

        public static func == (lhs: Subscribers.Demand, rhs: Subscribers.Demand) -> Bool {
            lhs.rawValue == rhs.rawValue
        }
    }
}
