// SPDX-License-Identifier: Apache-2.0
// The members of `NSLocale` that https://developer.apple.com/documentation/foundation/nslocale
// lists, its nested `Key`, and the conformances to `NSCopying` and `NSSecureCoding`
// (docs/spec/Foundation/Locale.md, "Declarations"). `NSLocale.LanguageDirection` is the type
// `Locale.LanguageDirection` names, as the Locale page states, so it is that type here.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension NSLocale: NSCopying {
    @objc(copyWithZone:)
    public func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSLocale.copy(with:)")
    }
}

extension NSLocale: NSSecureCoding {
    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSLocale.supportsSecureCoding")
    }

    @objc(encodeWithCoder:)
    public func encode(with coder: NSCoder) {
        nashiUnimplemented("NSLocale.encode(with:)")
    }
}

extension NSLocale {
    public typealias LanguageDirection = Locale.LanguageDirection

    public struct Key: Hashable, RawRepresentable, Sendable {
        public init(rawValue: String) {
            nashiUnimplemented("NSLocale.Key.init(rawValue:)")
        }

        public var rawValue: String {
            nashiUnimplemented("NSLocale.Key.rawValue")
        }

        public static func == (lhs: NSLocale.Key, rhs: NSLocale.Key) -> Bool {
            nashiUnimplemented("NSLocale.Key.==(_:_:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("NSLocale.Key.hash(into:)")
        }

        public static var identifier: NSLocale.Key { nashiUnimplemented("NSLocale.Key.identifier") }
        public static var languageCode: NSLocale.Key { nashiUnimplemented("NSLocale.Key.languageCode") }
        public static var countryCode: NSLocale.Key { nashiUnimplemented("NSLocale.Key.countryCode") }
        public static var scriptCode: NSLocale.Key { nashiUnimplemented("NSLocale.Key.scriptCode") }
        public static var variantCode: NSLocale.Key { nashiUnimplemented("NSLocale.Key.variantCode") }
        public static var exemplarCharacterSet: NSLocale.Key { nashiUnimplemented("NSLocale.Key.exemplarCharacterSet") }
        public static var calendar: NSLocale.Key { nashiUnimplemented("NSLocale.Key.calendar") }
        public static var collationIdentifier: NSLocale.Key { nashiUnimplemented("NSLocale.Key.collationIdentifier") }
        public static var usesMetricSystem: NSLocale.Key { nashiUnimplemented("NSLocale.Key.usesMetricSystem") }
        public static var measurementSystem: NSLocale.Key { nashiUnimplemented("NSLocale.Key.measurementSystem") }
        public static var decimalSeparator: NSLocale.Key { nashiUnimplemented("NSLocale.Key.decimalSeparator") }
        public static var groupingSeparator: NSLocale.Key { nashiUnimplemented("NSLocale.Key.groupingSeparator") }
        public static var currencySymbol: NSLocale.Key { nashiUnimplemented("NSLocale.Key.currencySymbol") }
        public static var currencyCode: NSLocale.Key { nashiUnimplemented("NSLocale.Key.currencyCode") }
        public static var collatorIdentifier: NSLocale.Key { nashiUnimplemented("NSLocale.Key.collatorIdentifier") }
        public static var quotationBeginDelimiterKey: NSLocale.Key { nashiUnimplemented("NSLocale.Key.quotationBeginDelimiterKey") }
        public static var quotationEndDelimiterKey: NSLocale.Key { nashiUnimplemented("NSLocale.Key.quotationEndDelimiterKey") }
        public static var alternateQuotationBeginDelimiterKey: NSLocale.Key { nashiUnimplemented("NSLocale.Key.alternateQuotationBeginDelimiterKey") }
        public static var alternateQuotationEndDelimiterKey: NSLocale.Key { nashiUnimplemented("NSLocale.Key.alternateQuotationEndDelimiterKey") }
    }

    // The user's locale and the system locale.
    public class var current: Locale { nashiUnimplemented("NSLocale.current") }
    public class var autoupdatingCurrent: Locale { nashiUnimplemented("NSLocale.autoupdatingCurrent") }
    public class var system: Locale { nashiUnimplemented("NSLocale.system") }
    public class var currentLocaleDidChangeNotification: NSNotification.Name {
        nashiUnimplemented("NSLocale.currentLocaleDidChangeNotification")
    }

    // Known identifiers and codes.
    public class var availableLocaleIdentifiers: [String] { nashiUnimplemented("NSLocale.availableLocaleIdentifiers") }
    public class var isoCountryCodes: [String] { nashiUnimplemented("NSLocale.isoCountryCodes") }
    public class var isoLanguageCodes: [String] { nashiUnimplemented("NSLocale.isoLanguageCodes") }
    public class var isoCurrencyCodes: [String] { nashiUnimplemented("NSLocale.isoCurrencyCodes") }
    public class var commonISOCurrencyCodes: [String] { nashiUnimplemented("NSLocale.commonISOCurrencyCodes") }
    public class var preferredLanguages: [String] { nashiUnimplemented("NSLocale.preferredLanguages") }

    // Converting between identifiers.
    public class func canonicalLocaleIdentifier(from string: String) -> String {
        nashiUnimplemented("NSLocale.canonicalLocaleIdentifier(from:)")
    }

    public class func canonicalLanguageIdentifier(from string: String) -> String {
        nashiUnimplemented("NSLocale.canonicalLanguageIdentifier(from:)")
    }

    public class func components(fromLocaleIdentifier string: String) -> [String: String] {
        nashiUnimplemented("NSLocale.components(fromLocaleIdentifier:)")
    }

    public class func localeIdentifier(fromComponents dict: [String: String]) -> String {
        nashiUnimplemented("NSLocale.localeIdentifier(fromComponents:)")
    }

    public class func localeIdentifier(fromWindowsLocaleCode lcid: UInt32) -> String? {
        nashiUnimplemented("NSLocale.localeIdentifier(fromWindowsLocaleCode:)")
    }

    public class func windowsLocaleCode(fromLocaleIdentifier localeIdentifier: String) -> UInt32 {
        nashiUnimplemented("NSLocale.windowsLocaleCode(fromLocaleIdentifier:)")
    }

    public class func characterDirection(forLanguage isoLangCode: String) -> NSLocale.LanguageDirection {
        nashiUnimplemented("NSLocale.characterDirection(forLanguage:)")
    }

    public class func lineDirection(forLanguage isoLangCode: String) -> NSLocale.LanguageDirection {
        nashiUnimplemented("NSLocale.lineDirection(forLanguage:)")
    }

    // Information about the locale.
    public var localeIdentifier: String { nashiUnimplemented("NSLocale.localeIdentifier") }
    public var languageIdentifier: String { nashiUnimplemented("NSLocale.languageIdentifier") }
    @available(iOS, deprecated: 27.3)
    public var countryCode: String? { nashiUnimplemented("NSLocale.countryCode") }
    public var regionCode: String? { nashiUnimplemented("NSLocale.regionCode") }
    public var languageCode: String { nashiUnimplemented("NSLocale.languageCode") }
    public var scriptCode: String? { nashiUnimplemented("NSLocale.scriptCode") }
    public var variantCode: String? { nashiUnimplemented("NSLocale.variantCode") }
    public var exemplarCharacterSet: CharacterSet { nashiUnimplemented("NSLocale.exemplarCharacterSet") }
    public var calendarIdentifier: String { nashiUnimplemented("NSLocale.calendarIdentifier") }
    public var collationIdentifier: String? { nashiUnimplemented("NSLocale.collationIdentifier") }
    public var collatorIdentifier: String { nashiUnimplemented("NSLocale.collatorIdentifier") }
    public var usesMetricSystem: Bool { nashiUnimplemented("NSLocale.usesMetricSystem") }
    public var decimalSeparator: String { nashiUnimplemented("NSLocale.decimalSeparator") }
    public var groupingSeparator: String { nashiUnimplemented("NSLocale.groupingSeparator") }
    public var currencyCode: String? { nashiUnimplemented("NSLocale.currencyCode") }
    public var currencySymbol: String { nashiUnimplemented("NSLocale.currencySymbol") }
    public var quotationBeginDelimiter: String { nashiUnimplemented("NSLocale.quotationBeginDelimiter") }
    public var quotationEndDelimiter: String { nashiUnimplemented("NSLocale.quotationEndDelimiter") }
    public var alternateQuotationBeginDelimiter: String { nashiUnimplemented("NSLocale.alternateQuotationBeginDelimiter") }
    public var alternateQuotationEndDelimiter: String { nashiUnimplemented("NSLocale.alternateQuotationEndDelimiter") }

    // Display names.
    public func object(forKey key: NSLocale.Key) -> Any? {
        nashiUnimplemented("NSLocale.object(forKey:)")
    }

    public func displayName(forKey key: NSLocale.Key, value: Any) -> String? {
        nashiUnimplemented("NSLocale.displayName(forKey:value:)")
    }

    public func localizedString(forLocaleIdentifier localeIdentifier: String) -> String {
        nashiUnimplemented("NSLocale.localizedString(forLocaleIdentifier:)")
    }

    public func localizedString(forCountryCode countryCode: String) -> String? {
        nashiUnimplemented("NSLocale.localizedString(forCountryCode:)")
    }

    public func localizedString(forLanguageCode languageCode: String) -> String? {
        nashiUnimplemented("NSLocale.localizedString(forLanguageCode:)")
    }

    public func localizedString(forScriptCode scriptCode: String) -> String? {
        nashiUnimplemented("NSLocale.localizedString(forScriptCode:)")
    }

    public func localizedString(forVariantCode variantCode: String) -> String? {
        nashiUnimplemented("NSLocale.localizedString(forVariantCode:)")
    }

    public func localizedString(forCollationIdentifier collationIdentifier: String) -> String? {
        nashiUnimplemented("NSLocale.localizedString(forCollationIdentifier:)")
    }

    public func localizedString(forCollatorIdentifier collatorIdentifier: String) -> String? {
        nashiUnimplemented("NSLocale.localizedString(forCollatorIdentifier:)")
    }

    public func localizedString(forCurrencyCode currencyCode: String) -> String? {
        nashiUnimplemented("NSLocale.localizedString(forCurrencyCode:)")
    }

    public func localizedString(forCalendarIdentifier calendarIdentifier: String) -> String? {
        nashiUnimplemented("NSLocale.localizedString(forCalendarIdentifier:)")
    }
}
