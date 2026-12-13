// SPDX-License-Identifier: Apache-2.0
// What `DateComponents` has in Apple's Foundation and swift-foundation leaves to the framework
// build (docs/spec/Foundation/DateComponents.md, "Declarations"):
// https://developer.apple.com/documentation/foundation/datecomponents (the conformance to
// `ReferenceConvertible`) and the four requirements of `_ObjectiveCBridgeable` as
// https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Calendar/DateComponents.swift
// declares them.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension DateComponents: ReferenceConvertible {
    public typealias ReferenceType = NSDateComponents

    public func _bridgeToObjectiveC() -> NSDateComponents {
        nashiUnimplemented("DateComponents._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ dateComponents: NSDateComponents, result: inout DateComponents?) {
        nashiUnimplemented("DateComponents._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ ns: NSDateComponents, result: inout DateComponents?) -> Bool {
        nashiUnimplemented("DateComponents._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSDateComponents?) -> DateComponents {
        nashiUnimplemented("DateComponents._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
