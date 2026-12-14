// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nstimezone: the class and
// https://developer.apple.com/documentation/foundation/nstimezone/default, the default time zone
// of the app, which `Date.description(with:)` reads when it is given a locale
// (docs/spec/Foundation/Date.md, A17). swift-foundation keeps that zone for this property; a zone
// set does not change `TimeZone.current` (`nstimezone_default_followed_by_time_zone_current`).

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials

@objc(NSTimeZone)
open class NSTimeZone: NSObject, NSSecureCoding, NSCopying, @unchecked Sendable {
    // Keyed fields recorded in docs/spec/Foundation/DateComponents.md, U12.
    open class var supportsSecureCoding: Bool { true }
    internal let value: TimeZone

    // Keep convenience initializer inheritance available across module boundaries.
    @usableFromInline
    internal init(_ value: TimeZone) {
        self.value = value
        super.init()
    }

    internal static func archiveObject(for value: TimeZone) -> NSTimeZone {
        if value == .autoupdatingCurrent { return NSLocalTimeZone() }
        return NSTimeZone(value)
    }

    @objc(initWithName:)
    public convenience init?(name tzName: String) {
        guard let zone = TimeZone(identifier: tzName) else { return nil }
        self.init(zone)
    }

    @objc open var name: String { value.identifier }

    open func secondsFromGMT(for aDate: Date) -> Int {
        value.secondsFromGMT(for: aDate)
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? TimeZone else { return false }
        return value == other
    }

    open override var hash: Int { value.hashValue }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "NS.name"),
              let zone = TimeZone(identifier: name as String)
        else { return nil }
        // The archive may omit NS.data (docs/spec/Foundation/TimeZone.md, U39).
        if coder.containsValue(forKey: "NS.data"),
           coder.decodeObject(of: NSData.self, forKey: "NS.data") == nil {
            if coder.error == nil {
                coder.failWithError(codingError())
            }
            return nil
        }
        value = zone
        super.init()
    }

    open func encode(with coder: NSCoder) {
        let name = value.identifier
        let data = self.data
        let object = data.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
        coder.encode(name as NSString, forKey: "NS.name")
        coder.encode(object, forKey: "NS.data")
    }

    open class var `default`: TimeZone {
        get {
            TimeZone._default
        }
        set {
            TimeZone._default = newValue
        }
    }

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

    @_silgen_name("_NashiNSTimeZoneInitForSecondsFromGMT")
    public convenience init(forSecondsFromGMT seconds: Int)

    // The imported nonfailable signature can return a zero reference (TimeZone memo, U37 and U40).
    // Keep that representation at the initializer boundary.
    @usableFromInline
    @_silgen_name("_NashiNSTimeZoneInitForSecondsFromGMT")
    internal static func initForSecondsFromGMT(_ seconds: Int) -> NSTimeZone {
        guard seconds != .min, let value = TimeZone(secondsFromGMT: seconds) else {
            return unsafeBitCast(nil as NSTimeZone?, to: NSTimeZone.self)
        }
        return NSFixedOffsetTimeZone(value)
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

    @objc open func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}

// Concrete storage for the offset initializer (TimeZone memo, U41).
internal final class NSFixedOffsetTimeZone: NSTimeZone, @unchecked Sendable {}

// The local-zone archive carries its identity entirely in the class record (U12).
@objc(NSLocalTimeZone)
internal final class NSLocalTimeZone: NSTimeZone, @unchecked Sendable {
    // docs/spec/Foundation/TimeZone.md U29–U36. The local archive supports secure reads.
    override class var supportsSecureCoding: Bool { true }

    internal init() {
        super.init(.autoupdatingCurrent)
    }

    required init?(coder: NSCoder) {
        super.init(.autoupdatingCurrent)
    }

    override func encode(with coder: NSCoder) {
        // The local zone has no keyed fields.
    }
}
