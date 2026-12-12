// SPDX-License-Identifier: Apache-2.0
// What `Date` has in Apple's Foundation and swift-foundation leaves to the framework build
// (docs/spec/Foundation/Date.md, "Declarations"):
// https://developer.apple.com/documentation/foundation/date (the conformance to
// `ReferenceConvertible`), the four requirements of `_ObjectiveCBridgeable` as
// https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Date.swift
// declares them, each of which carries the instant across unchanged as that file's framework
// build does (an absent `NSDate` ends the process in the unconditional one), and
// https://developer.apple.com/documentation/foundation/date/customplaygroundquicklook.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension Date: ReferenceConvertible {
    public typealias ReferenceType = NSDate

    public func _bridgeToObjectiveC() -> NSDate {
        NSDate(timeIntervalSinceReferenceDate: timeIntervalSinceReferenceDate)
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSDate, result: inout Date?) {
        result = x.value
    }

    public static func _conditionallyBridgeFromObjectiveC(_ x: NSDate, result: inout Date?) -> Bool {
        result = x.value
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSDate?) -> Date {
        source!.value
    }
}

extension NSDate: _HasCustomAnyHashableRepresentation {
    /// An NSDate as a key is the Date it bridges to (docs/spec/Foundation/ValueClasses.md, D50).
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(value)
    }
}

extension Date {
    @available(*, deprecated, message: "Date.customPlaygroundQuickLook will be removed in a future Swift version")
    public var customPlaygroundQuickLook: PlaygroundQuickLook {
        nashiUnimplemented("Date.customPlaygroundQuickLook")
    }
}
