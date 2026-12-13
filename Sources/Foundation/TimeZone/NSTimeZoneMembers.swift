// SPDX-License-Identifier: Apache-2.0
// The members of https://developer.apple.com/documentation/foundation/nstimezone that
// Sources/Foundation/Date/NSTimeZone.swift does not declare, `NSTimeZone.NameStyle`, and the
// conformance of swift-foundation's `TimeZone` to `ReferenceConvertible` with the four
// requirements of `_ObjectiveCBridgeable` as
// https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/TimeZone/TimeZone.swift
// declares them (docs/spec/Foundation/TimeZone.md).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension NSTimeZone {
    /// The vendored `TimeZone.NameStyle` is the enumeration; on iOS the alias goes the other way
    /// (docs/spec/Foundation/TimeZone.md, "On the target").
    public typealias NameStyle = TimeZone.NameStyle

    open class var local: TimeZone {
        nashiUnimplemented("NSTimeZone.local")
    }

    open class var system: TimeZone {
        nashiUnimplemented("NSTimeZone.system")
    }

    open class func resetSystemTimeZone() {
        nashiUnimplemented("NSTimeZone.resetSystemTimeZone()")
    }

    public convenience init?(name tzName: String, data aData: Data?) {
        nashiUnimplemented("NSTimeZone.init(name:data:)")
    }

    public convenience init?(abbreviation: String) {
        nashiUnimplemented("NSTimeZone.init(abbreviation:)")
    }

    public convenience init(forSecondsFromGMT seconds: Int) {
        nashiUnimplemented("NSTimeZone.init(forSecondsFromGMT:)")
    }

    open class var knownTimeZoneNames: [String] {
        nashiUnimplemented("NSTimeZone.knownTimeZoneNames")
    }

    open class var abbreviationDictionary: [String: String] {
        get { nashiUnimplemented("NSTimeZone.abbreviationDictionary") }
        set { nashiUnimplemented("NSTimeZone.abbreviationDictionary") }
    }

    open class var timeZoneDataVersion: String {
        nashiUnimplemented("NSTimeZone.timeZoneDataVersion")
    }

    open var abbreviation: String? {
        nashiUnimplemented("NSTimeZone.abbreviation")
    }

    open func abbreviation(for aDate: Date) -> String? {
        nashiUnimplemented("NSTimeZone.abbreviation(for:)")
    }

    open var secondsFromGMT: Int {
        nashiUnimplemented("NSTimeZone.secondsFromGMT")
    }

    open var data: Data {
        nashiUnimplemented("NSTimeZone.data")
    }

    open var isDaylightSavingTime: Bool {
        nashiUnimplemented("NSTimeZone.isDaylightSavingTime")
    }

    open func isDaylightSavingTime(for aDate: Date) -> Bool {
        nashiUnimplemented("NSTimeZone.isDaylightSavingTime(for:)")
    }

    open var daylightSavingTimeOffset: TimeInterval {
        nashiUnimplemented("NSTimeZone.daylightSavingTimeOffset")
    }

    open func daylightSavingTimeOffset(for aDate: Date) -> TimeInterval {
        nashiUnimplemented("NSTimeZone.daylightSavingTimeOffset(for:)")
    }

    open var nextDaylightSavingTimeTransition: Date? {
        nashiUnimplemented("NSTimeZone.nextDaylightSavingTimeTransition")
    }

    open func nextDaylightSavingTimeTransition(after aDate: Date) -> Date? {
        nashiUnimplemented("NSTimeZone.nextDaylightSavingTimeTransition(after:)")
    }

    open func isEqual(to aTimeZone: TimeZone) -> Bool {
        nashiUnimplemented("NSTimeZone.isEqual(to:)")
    }

    open func localizedName(_ style: NSTimeZone.NameStyle, locale: Locale?) -> String? {
        nashiUnimplemented("NSTimeZone.localizedName(_:locale:)")
    }

    @objc open override var description: String {
        nashiUnimplemented("NSTimeZone.description")
    }
}

extension NSTimeZone: NSCopying {
    @objc open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSTimeZone.copy(with:)")
    }
}

extension NSTimeZone: @unchecked Sendable {}

extension NSTimeZone: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        nashiUnimplemented("NSTimeZone._toCustomAnyHashable()")
    }
}

extension TimeZone: ReferenceConvertible {
    public typealias ReferenceType = NSTimeZone
}

extension TimeZone: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSTimeZone

    public func _bridgeToObjectiveC() -> NSTimeZone {
        nashiUnimplemented("TimeZone._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSTimeZone, result: inout TimeZone?) {
        nashiUnimplemented("TimeZone._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSTimeZone, result: inout TimeZone?) -> Bool {
        nashiUnimplemented("TimeZone._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSTimeZone?) -> TimeZone {
        nashiUnimplemented("TimeZone._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
