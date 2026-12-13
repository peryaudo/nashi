// SPDX-License-Identifier: Apache-2.0
// The bridge of `Decimal` to `NSDecimalNumber` (docs/spec/Foundation/Decimal.md,
// https://developer.apple.com/documentation/foundation/decimal "Using reference types"), with
// the four requirements of `_ObjectiveCBridgeable` as Apple's framework build declares them in
// https://github.com/swiftlang/swift-foundation/blob/5fa10afe2b806f979c8a888e8bdeef0b321bf33c/Sources/FoundationEssentials/Decimal/Decimal+Compatibility.swift

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension Decimal: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSDecimalNumber {
        nashiUnimplemented("Decimal._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSDecimalNumber, result: inout Decimal?) {
        nashiUnimplemented("Decimal._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSDecimalNumber, result: inout Decimal?) -> Bool {
        nashiUnimplemented("Decimal._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSDecimalNumber?) -> Decimal {
        nashiUnimplemented("Decimal._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
