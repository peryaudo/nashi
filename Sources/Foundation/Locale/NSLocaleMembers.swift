// SPDX-License-Identifier: Apache-2.0
// The members of `NSLocale` that https://developer.apple.com/documentation/foundation/nslocale
// lists, its nested `Key`, and the conformances to `NSCopying` and `NSSecureCoding`
// (docs/spec/Foundation/Locale.md, "Declarations"). `NSLocale.LanguageDirection` is the type
// `Locale.LanguageDirection` names, as the Locale page states, so it is that type here.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials
import FoundationInternationalization

extension NSLocale: NSCopying {
    @objc(copyWithZone:)
    public func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}

extension NSLocale: NSSecureCoding {
    public class var supportsSecureCoding: Bool {
        true
    }

    @objc(encodeWithCoder:)
    public func encode(with coder: NSCoder) {
        coder.encode(localeIdentifier as NSString, forKey: "NS.identifier")
    }
}

extension NSLocale {
    public typealias LanguageDirection = Locale.LanguageDirection

    public struct Key: Hashable, RawRepresentable, Sendable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public static func == (lhs: NSLocale.Key, rhs: NSLocale.Key) -> Bool {
            lhs.rawValue == rhs.rawValue
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(rawValue)
        }

        public static let identifier = NSLocale.Key(rawValue: "kCFLocaleIdentifierKey")
        public static let languageCode = NSLocale.Key(rawValue: "kCFLocaleLanguageCodeKey")
        public static let countryCode = NSLocale.Key(rawValue: "kCFLocaleCountryCodeKey")
        public static let scriptCode = NSLocale.Key(rawValue: "kCFLocaleScriptCodeKey")
        public static let variantCode = NSLocale.Key(rawValue: "kCFLocaleVariantCodeKey")
        public static let exemplarCharacterSet = NSLocale.Key(rawValue: "kCFLocaleExemplarCharacterSetKey")
        public static let calendar = NSLocale.Key(rawValue: "kCFLocaleCalendarKey")
        public static let collationIdentifier = NSLocale.Key(rawValue: "collation")
        public static let usesMetricSystem = NSLocale.Key(rawValue: "kCFLocaleUsesMetricSystemKey")
        public static let measurementSystem = NSLocale.Key(rawValue: "kCFLocaleMeasurementSystemKey")
        public static let decimalSeparator = NSLocale.Key(rawValue: "kCFLocaleDecimalSeparatorKey")
        public static let groupingSeparator = NSLocale.Key(rawValue: "kCFLocaleGroupingSeparatorKey")
        public static let currencySymbol = NSLocale.Key(rawValue: "kCFLocaleCurrencySymbolKey")
        public static let currencyCode = NSLocale.Key(rawValue: "currency")
        public static let collatorIdentifier = NSLocale.Key(rawValue: "kCFLocaleCollatorIdentifierKey")
        public static let quotationBeginDelimiterKey = NSLocale.Key(rawValue: "kCFLocaleQuotationBeginDelimiterKey")
        public static let quotationEndDelimiterKey = NSLocale.Key(rawValue: "kCFLocaleQuotationEndDelimiterKey")
        public static let alternateQuotationBeginDelimiterKey = NSLocale.Key(rawValue: "kCFLocaleAlternateQuotationBeginDelimiterKey")
        public static let alternateQuotationEndDelimiterKey = NSLocale.Key(rawValue: "kCFLocaleAlternateQuotationEndDelimiterKey")
    }

    // The user's locale and the system locale.
    public class var current: Locale { Locale.current }
    public class var autoupdatingCurrent: Locale { Locale.autoupdatingCurrent }
    public class var system: Locale { Locale(identifier: "") }
    public class var currentLocaleDidChangeNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "kCFLocaleCurrentLocaleDidChangeNotification")
    }

    // Known identifiers and codes.
    public class var availableLocaleIdentifiers: [String] { Locale.availableIdentifiers }
    public class var isoCountryCodes: [String] { Locale._legacyISORegionCodes }
    public class var isoLanguageCodes: [String] { Locale.LanguageCode.isoLanguageCodes.map(\.identifier) }
    public class var isoCurrencyCodes: [String] { Locale.Currency.isoCurrencies.map(\.identifier) }
    public class var commonISOCurrencyCodes: [String] { Locale.commonISOCurrencyCodes }
    public class var preferredLanguages: [String] { Locale.preferredLanguages }

    // Converting between identifiers.
    public class func canonicalLocaleIdentifier(from string: String) -> String {
        Locale._canonicalLocaleIdentifier(from: string)
    }

    public class func canonicalLanguageIdentifier(from string: String) -> String {
        Locale.canonicalLanguageIdentifier(from: string)
    }

    public class func components(fromLocaleIdentifier string: String) -> [String: String] {
        Locale._legacyComponents(fromIdentifier: string)
    }

    public class func localeIdentifier(fromComponents dict: [String: String]) -> String {
        Locale.identifier(fromComponents: dict)
    }

    public class func localeIdentifier(fromWindowsLocaleCode lcid: UInt32) -> String? {
        Locale.identifier(fromWindowsLocaleCode: Int(lcid))
    }

    public class func windowsLocaleCode(fromLocaleIdentifier localeIdentifier: String) -> UInt32 {
        UInt32(Locale.windowsLocaleCode(fromIdentifier: localeIdentifier) ?? 0)
    }

    public class func characterDirection(forLanguage isoLangCode: String) -> NSLocale.LanguageDirection {
        Locale.Language(identifier: isoLangCode).characterDirection
    }

    public class func lineDirection(forLanguage isoLangCode: String) -> NSLocale.LanguageDirection {
        Locale.Language(identifier: isoLangCode).lineLayoutDirection
    }

    // Information about the locale.
    public var localeIdentifier: String { locale.identifier }
    public var languageIdentifier: String {
        let components = Locale.Language.Components(identifier: localeIdentifier)
        return Locale.identifier(.bcp47, from: components._identifier)
    }
    @available(iOS, deprecated: 27.3)
    public var countryCode: String? { regionCode }
    public var regionCode: String? { locale.region?.identifier }
    public var languageCode: String { locale.language.languageCode?.identifier ?? "" }
    public var scriptCode: String? {
        Locale.Language.Components(identifier: localeIdentifier).script?.identifier
    }
    public var variantCode: String? { locale.variant?.identifier }
    public var exemplarCharacterSet: CharacterSet { locale.exemplarCharacterSet ?? CharacterSet() }
    public var calendarIdentifier: String { locale.calendar.identifier._cfCalendarIdentifier }
    public var collationIdentifier: String? { locale.collation.identifier }
    public var collatorIdentifier: String { locale.collatorIdentifier ?? locale.identifier }
    public var usesMetricSystem: Bool { locale.measurementSystem != .us }
    public var decimalSeparator: String { locale.decimalSeparator ?? "" }
    public var groupingSeparator: String { locale.groupingSeparator ?? "" }
    public var currencyCode: String? { locale.currency?.identifier }
    public var currencySymbol: String { locale.currencySymbol ?? "" }
    public var quotationBeginDelimiter: String { locale.quotationBeginDelimiter ?? "" }
    public var quotationEndDelimiter: String { locale.quotationEndDelimiter ?? "" }
    public var alternateQuotationBeginDelimiter: String { locale.alternateQuotationBeginDelimiter ?? "" }
    public var alternateQuotationEndDelimiter: String { locale.alternateQuotationEndDelimiter ?? "" }

    // Display names.
    public func object(forKey key: NSLocale.Key) -> Any? {
        switch key {
        case .identifier: return localeIdentifier
        case .languageCode: return languageCode
        case .countryCode: return regionCode
        case .scriptCode: return scriptCode
        case .variantCode: return variantCode
        case .exemplarCharacterSet: return exemplarCharacterSet
        case .calendar: return locale.calendar
        case .collationIdentifier: return collationIdentifier
        case .usesMetricSystem: return usesMetricSystem
        case .decimalSeparator: return decimalSeparator
        case .groupingSeparator: return groupingSeparator
        case .currencySymbol: return currencySymbol
        case .currencyCode: return currencyCode
        case .collatorIdentifier: return collatorIdentifier
        case .quotationBeginDelimiterKey: return quotationBeginDelimiter
        case .quotationEndDelimiterKey: return quotationEndDelimiter
        case .alternateQuotationBeginDelimiterKey: return alternateQuotationBeginDelimiter
        case .alternateQuotationEndDelimiterKey: return alternateQuotationEndDelimiter
        case .measurementSystem:
            switch legacyMeasurementSystem {
            case .us: return "U.S."
            case .uk: return "U.K."
            default: return "Metric"
            }
        default: return nil
        }
    }

    private var legacyMeasurementSystem: Locale.MeasurementSystem {
        let identifier = localeIdentifier
        let parts = identifier.split(separator: "@", maxSplits: 1, omittingEmptySubsequences: false)
        if parts.count == 2 {
            for entry in parts[1].split(separator: ";") {
                let pair = entry.split(separator: "=", maxSplits: 1)
                guard pair.count == 2, pair[0].lowercased() == "measure" else { continue }
                let value = pair[1].lowercased()
                switch value {
                case "ussystem": return .us
                case "uksystem", "imperial": return .uk
                default:
                    if value.utf8.allSatisfy({ (97...122).contains($0) || (48...57).contains($0) || $0 == 45 || $0 == 95 }) {
                        return .metric
                    }
                }
            }
        }

        switch locale.region?.identifier {
        case "GB", "MM", "UK": return .uk
        case "LR", "US": return .us
        case .some: return .metric
        case nil: break
        }

        let base = String(parts.first ?? "")
        guard !base.isEmpty else { return .us }
        let language = Locale.Language.Components(identifier: base).languageCode?.identifier ?? base
        if Self.legacyUKMeasurementLanguages.contains(language) { return .uk }
        if Self.legacyUSMeasurementLanguages.contains(language) { return .us }
        if (2...3).contains(language.utf8.count),
           language.utf8.allSatisfy({ (97...122).contains($0) }) {
            return .metric
        }
        return Locale(identifier: base).measurementSystem
    }

    // The complete two- and three-letter classification is stored as the two
    // nonmetric sets. All other codes in that domain are metric (Locale memo, U50).
    private static let legacyUKMeasurementLanguages: Set<String> = Set("""
        ahk ang anl blk bur bwe cbl cek cey cfm ckn clj clt cmr cnb cnh cnk cnw cnx cor csh csj
        csv csy ctd cth cy cym czt dao dnu dnv eky enm gd ghc ghk gla hlt hpo int jkm jmn kac
        kjp kkh ksw kvl kvq kvt kvy kw kxf kxk kyu lpn lsi lzn mhx mnw mwq mwt my mya nlq npg
        nqq nqy nrn ntx nun obr oco omx owl pce pdu pld pll prk pwo pyx pyy pzn raw rbb rhg ril
        rki rme rmw rtc sco sez shn tco tcp tjl tlq trl tvn ukk umn wel weu wlm xpi zkd zyp
        """.split(whereSeparator: \.isWhitespace).map(String.init))

    private static let legacyUSMeasurementLanguages: Set<String> = Set("""
        aaq acv aht akz ale apj apk apl apm apw ari arp ase ats atw blh bsq bza cad cea chh chl
        chn cho chr chy cic ciw cjh cku clm col com coq crd cro crz csm css cst csz ctc ctm cup
        dak dee del ems en eng esi esk ess esu eya fla frc gbo gec ggb glr gol grb grj grv gry
        gul haa haw hid hnj hoi hop hup hwc ik iml ing iow ipk kee kic kio kjq kju kla klu koy
        kpe kqo krb krn krw ksk kss ktw kuu kyh kyl lir lkt lmw lom lou lui lut mev mez mhq mia
        mik mjd mjy mnr mod mov mrc mus mww myh mzj nav ncz nez nmu nnt nok nsq nsz nv obi oma
        ood osa oub pao par paw pdc peb peq pim pmw pom poo pot puy qua qui qun qwt qyp sac see
        ser shh sht sis sjw ska skd slh sln sno spo taa tau tcb tew tfn til tix tja tli tol tow
        tqn tqw tub tun tuu twa twf uma umu und unm ute vai veo waa wac wam was wic win wiy wnw
        wyn xaw xch xnt xpe xpq yak yok yuc yuf yum yur zun
        """.split(whereSeparator: \.isWhitespace).map(String.init))

    public func displayName(forKey key: NSLocale.Key, value: Any) -> String? {
        guard let value = value as? String else { return nil }
        switch key {
        case .identifier: return localizedString(forLocaleIdentifier: value)
        case .languageCode: return localizedString(forLanguageCode: value)
        case .countryCode: return localizedString(forCountryCode: value)
        case .scriptCode: return localizedString(forScriptCode: value)
        case .variantCode: return localizedString(forVariantCode: value)
        case .currencyCode: return localizedString(forCurrencyCode: value)
        case .calendar: return localizedString(forCalendarIdentifier: value)
        case .collationIdentifier: return localizedString(forCollationIdentifier: value)
        case .collatorIdentifier: return localizedString(forCollatorIdentifier: value)
        case .currencySymbol: return locale._localizedString(forCurrencySymbol: value)
        default: return nil
        }
    }

    public func localizedString(forLocaleIdentifier localeIdentifier: String) -> String {
        localeIdentifier.isEmpty ? "" : (locale.localizedString(forIdentifier: localeIdentifier) ?? localeIdentifier)
    }

    public func localizedString(forCountryCode countryCode: String) -> String? {
        locale.localizedString(forRegionCode: countryCode)
    }

    public func localizedString(forLanguageCode languageCode: String) -> String? {
        locale.localizedString(forLanguageCode: languageCode)
    }

    public func localizedString(forScriptCode scriptCode: String) -> String? {
        locale.localizedString(forScriptCode: scriptCode)
    }

    public func localizedString(forVariantCode variantCode: String) -> String? {
        locale.localizedString(forVariantCode: variantCode)
    }

    public func localizedString(forCollationIdentifier collationIdentifier: String) -> String? {
        locale.localizedString(forCollationIdentifier: collationIdentifier)
    }

    public func localizedString(forCollatorIdentifier collatorIdentifier: String) -> String? {
        locale.localizedString(forCollatorIdentifier: collatorIdentifier)
    }

    public func localizedString(forCurrencyCode currencyCode: String) -> String? {
        locale.localizedString(forCurrencyCode: currencyCode)
    }

    public func localizedString(forCalendarIdentifier calendarIdentifier: String) -> String? {
        guard let identifier = Calendar.Identifier._nashiLocaleCalendarIdentifier(calendarIdentifier) else { return nil }
        return locale.localizedString(for: identifier)
    }
}
