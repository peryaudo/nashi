// SPDX-License-Identifier: Apache-2.0
// The bridge of `Decimal` to `NSDecimalNumber` (docs/spec/Foundation/Decimal.md,
// https://developer.apple.com/documentation/foundation/decimal "Using reference types"), with
// the four requirements of `_ObjectiveCBridgeable` as Apple's framework build declares them in
// https://github.com/swiftlang/swift-foundation/blob/5fa10afe2b806f979c8a888e8bdeef0b321bf33c/Sources/FoundationEssentials/Decimal/Decimal+Compatibility.swift

import ObjectiveC
import FoundationEssentials

extension Decimal: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSDecimalNumber {
        NSDecimalNumber(decimal: self)
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSDecimalNumber, result: inout Decimal?) {
        result = x.decimalValue
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSDecimalNumber, result: inout Decimal?) -> Bool {
        result = input.decimalValue
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSDecimalNumber?) -> Decimal {
        source?.decimalValue ?? Decimal()
    }
}
