// SPDX-License-Identifier: Apache-2.0
// What `Calendar` has in Apple's Foundation and swift-foundation leaves to the framework build
// (docs/spec/Foundation/Calendar.md, "On the target"):
// https://developer.apple.com/documentation/foundation/calendar (the conformance to
// `ReferenceConvertible`) and the four requirements of `_ObjectiveCBridgeable` as
// https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Calendar/Calendar.swift
// declares them.

import ObjectiveC
import FoundationEssentials

extension Calendar: ReferenceConvertible {
    public typealias ReferenceType = NSCalendar

    public func _bridgeToObjectiveC() -> NSCalendar {
        NSCalendar(self)
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSCalendar, result: inout Calendar?) {
        result = input.value
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSCalendar, result: inout Calendar?) -> Bool {
        _forceBridgeFromObjectiveC(input, result: &result)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSCalendar?) -> Calendar {
        source!.value
    }
}
