// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nscalendar: the class, also used as
// `Calendar.ReferenceType` (docs/spec/Foundation/Calendar.md, "On the target"). The page lists
// the conformance to `NSCopying`, which `ReferenceConvertible.ReferenceType` requires.
// For the Calendar bridge and CF identifier spelling, see swiftlang/swift-foundation
// Sources/FoundationInternationalization/Calendar/Calendar_ObjC.swift and
// Sources/FoundationEssentials/Calendar/Calendar.swift.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials

@objc(NSCalendar)
open class NSCalendar: NSObject, NSCopying, NSSecureCoding {
    public struct Identifier: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public static let gregorian = Self(rawValue: Calendar.Identifier.gregorian._cfCalendarIdentifier)
        public static let buddhist = Self(rawValue: Calendar.Identifier.buddhist._cfCalendarIdentifier)
        public static let chinese = Self(rawValue: Calendar.Identifier.chinese._cfCalendarIdentifier)
        public static let coptic = Self(rawValue: Calendar.Identifier.coptic._cfCalendarIdentifier)
        public static let ethiopicAmeteMihret = Self(rawValue: Calendar.Identifier.ethiopicAmeteMihret._cfCalendarIdentifier)
        public static let ethiopicAmeteAlem = Self(rawValue: Calendar.Identifier.ethiopicAmeteAlem._cfCalendarIdentifier)
        public static let hebrew = Self(rawValue: Calendar.Identifier.hebrew._cfCalendarIdentifier)
        public static let ISO8601 = Self(rawValue: Calendar.Identifier.iso8601._cfCalendarIdentifier)
        public static let indian = Self(rawValue: Calendar.Identifier.indian._cfCalendarIdentifier)
        public static let islamic = Self(rawValue: Calendar.Identifier.islamic._cfCalendarIdentifier)
        public static let islamicCivil = Self(rawValue: Calendar.Identifier.islamicCivil._cfCalendarIdentifier)
        public static let japanese = Self(rawValue: Calendar.Identifier.japanese._cfCalendarIdentifier)
        public static let persian = Self(rawValue: Calendar.Identifier.persian._cfCalendarIdentifier)
        public static let republicOfChina = Self(rawValue: Calendar.Identifier.republicOfChina._cfCalendarIdentifier)
        public static let islamicTabular = Self(rawValue: Calendar.Identifier.islamicTabular._cfCalendarIdentifier)
        public static let islamicUmmAlQura = Self(rawValue: Calendar.Identifier.islamicUmmAlQura._cfCalendarIdentifier)
    }

    // Keyed fields follow docs/spec/Foundation/DateComponents.md U12 and Foundation/NSCoding.md R9.
    open class var supportsSecureCoding: Bool { true }
    internal private(set) var value: Calendar

    internal init(_ value: Calendar) {
        self.value = value
        super.init()
    }

    public convenience init?(identifier calendarIdentifierConstant: Identifier) {
        guard let identifier = Calendar.Identifier(identifierString: calendarIdentifierConstant.rawValue),
              identifier._cfCalendarIdentifier == calendarIdentifierConstant.rawValue
        else { return nil }
        self.init(Calendar(identifier: identifier))
    }

    open var calendarIdentifier: Identifier {
        Identifier(rawValue: value.identifier._cfCalendarIdentifier)
    }

    public convenience init?(calendarIdentifier calendarIdentifierConstant: Identifier) {
        self.init(identifier: calendarIdentifierConstant)
    }

    open var firstWeekday: Int {
        get { value.firstWeekday }
        set { value.firstWeekday = newValue }
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              let name = coder.decodeObject(of: NSString.self, forKey: "NS.identifier"),
              let identifier = Calendar.Identifier(identifierString: name as String)
        else {
            if coder.error == nil { coder.failWithError(codingError()) }
            return nil
        }

        var calendar = Calendar(identifier: identifier)
        if coder.containsValue(forKey: "NS.locale") {
            guard let locale = coder.decodeObject(of: NSLocale.self, forKey: "NS.locale")
            else { return nil }
            calendar.locale = locale.locale
        }
        if coder.containsValue(forKey: "NS.timezone") {
            guard let zone = coder.decodeObject(of: NSTimeZone.self, forKey: "NS.timezone")
            else { return nil }
            calendar.timeZone = zone.value
        }
        if coder.containsValue(forKey: "NS.firstwkdy") {
            calendar.firstWeekday = coder.decodeInteger(forKey: "NS.firstwkdy")
        }
        if coder.containsValue(forKey: "NS.mindays") {
            calendar.minimumDaysInFirstWeek = coder.decodeInteger(forKey: "NS.mindays")
        }
        guard coder.error == nil else { return nil }
        value = calendar
        super.init()
    }

    open func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else { return coder.failWithError(codingError()) }
        let snapshot = value
        coder.encode(snapshot.identifier._cfCalendarIdentifier as NSString, forKey: "NS.identifier")
        if let locale = snapshot.locale {
            coder.encode(NSLocale(localeIdentifier: locale.identifier), forKey: "NS.locale")
        }
        coder.encode(NSTimeZone.archiveObject(for: snapshot.timeZone), forKey: "NS.timezone")
        coder.encode(snapshot.firstWeekday, forKey: "NS.firstwkdy")
        coder.encode(snapshot.minimumDaysInFirstWeek, forKey: "NS.mindays")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        NSCalendar(value)
    }
}
