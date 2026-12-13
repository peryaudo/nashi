// SPDX-License-Identifier: Apache-2.0
// The members of https://developer.apple.com/documentation/foundation/nstimezone that
// Sources/Foundation/Date/NSTimeZone.swift does not declare, `NSTimeZone.NameStyle`, and the
// conformance of swift-foundation's `TimeZone` to `ReferenceConvertible` with the four
// requirements of `_ObjectiveCBridgeable` as
// https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/TimeZone/TimeZone.swift
// declares them (docs/spec/Foundation/TimeZone.md).

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials

extension NSTimeZone {
    /// The vendored `TimeZone.NameStyle` is the enumeration; on iOS the alias goes the other way
    /// (docs/spec/Foundation/TimeZone.md, "On the target").
    public typealias NameStyle = TimeZone.NameStyle

    open class var local: TimeZone {
        .autoupdatingCurrent
    }

    open class var system: TimeZone {
        .current
    }

    open class func resetSystemTimeZone() {
        _ = TimeZone._resetSystemTimeZone()
    }

    public convenience init?(name tzName: String, data aData: Data?) {
        self.init(name: tzName)
    }

    public convenience init?(abbreviation: String) {
        guard let zone = TimeZone(abbreviation: abbreviation) else { return nil }
        self.init(zone)
    }

    public convenience init(forSecondsFromGMT seconds: Int) {
        self.init(TimeZone(secondsFromGMT: seconds)!)
    }

    open class var knownTimeZoneNames: [String] {
        TimeZone.knownTimeZoneIdentifiers
    }

    open class var abbreviationDictionary: [String: String] {
        get { TimeZone.abbreviationDictionary }
        set { TimeZone.abbreviationDictionary = newValue }
    }

    open class var timeZoneDataVersion: String {
        TimeZone.timeZoneDataVersion
    }

    open var abbreviation: String? {
        value.abbreviation()
    }

    open func abbreviation(for aDate: Date) -> String? {
        value.abbreviation(for: aDate)
    }

    open var secondsFromGMT: Int {
        value.secondsFromGMT()
    }

    open var data: Data {
        TimeZone._dataFromTZFile(name)
    }

    open var isDaylightSavingTime: Bool {
        value.isDaylightSavingTime()
    }

    open func isDaylightSavingTime(for aDate: Date) -> Bool {
        value.isDaylightSavingTime(for: aDate)
    }

    open var daylightSavingTimeOffset: TimeInterval {
        value.daylightSavingTimeOffset()
    }

    open func daylightSavingTimeOffset(for aDate: Date) -> TimeInterval {
        value.daylightSavingTimeOffset(for: aDate)
    }

    open var nextDaylightSavingTimeTransition: Date? {
        value.nextDaylightSavingTimeTransition
    }

    open func nextDaylightSavingTimeTransition(after aDate: Date) -> Date? {
        value.nextDaylightSavingTimeTransition(after: aDate)
    }

    open func isEqual(to aTimeZone: TimeZone) -> Bool {
        value == aTimeZone
    }

    open func localizedName(_ style: NSTimeZone.NameStyle, locale: Locale?) -> String? {
        let zone = name == "GMT" ? TimeZone(identifier: "UTC")! : value
        return zone.localizedName(for: style, locale: locale)
    }

    @objc open override var description: String {
        let date = Date()
        let abbreviation = value.abbreviation(for: date) ?? name
        let suffix = value.isDaylightSavingTime(for: date) ? " (Daylight)" : ""
        return "\(name) (\(abbreviation)) offset \(value.secondsFromGMT(for: date))\(suffix)"
    }
}

extension NSTimeZone: NSCopying {
    @objc open func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}

extension NSTimeZone: @unchecked Sendable {}

extension NSTimeZone: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(value)
    }
}

extension TimeZone: ReferenceConvertible {
    public typealias ReferenceType = NSTimeZone
}

extension TimeZone: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSTimeZone

    public func _bridgeToObjectiveC() -> NSTimeZone {
        NSTimeZone.archiveObject(for: self)
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSTimeZone, result: inout TimeZone?) {
        result = input.value
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSTimeZone, result: inout TimeZone?) -> Bool {
        result = input.value
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSTimeZone?) -> TimeZone {
        source!.value
    }
}
