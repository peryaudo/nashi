// SPDX-License-Identifier: Apache-2.0
// What `Date` has in Apple's Foundation and swift-foundation leaves to the framework build
// (docs/spec/Foundation/Date.md, "Declarations"):
// https://developer.apple.com/documentation/foundation/date (the conformance to
// `ReferenceConvertible`), the four requirements of `_ObjectiveCBridgeable` as
// https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Date.swift
// declares them, and
// https://developer.apple.com/documentation/foundation/date/customplaygroundquicklook.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension Date: ReferenceConvertible {
    public typealias ReferenceType = NSDate

    public func _bridgeToObjectiveC() -> NSDate {
        nashiUnimplemented("Date._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSDate, result: inout Date?) {
        nashiUnimplemented("Date._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ x: NSDate, result: inout Date?) -> Bool {
        nashiUnimplemented("Date._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSDate?) -> Date {
        nashiUnimplemented("Date._unconditionallyBridgeFromObjectiveC(_:)")
    }
}

extension Date {
    @available(*, deprecated, message: "Date.customPlaygroundQuickLook will be removed in a future Swift version")
    public var customPlaygroundQuickLook: PlaygroundQuickLook {
        nashiUnimplemented("Date.customPlaygroundQuickLook")
    }
}
