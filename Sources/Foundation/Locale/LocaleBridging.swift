// SPDX-License-Identifier: Apache-2.0
// What `Locale` has in Apple's Foundation and swift-foundation leaves to the framework build
// (docs/spec/Foundation/Locale.md, "Declarations"): from
// https://developer.apple.com/documentation/foundation/locale the conformance to
// `ReferenceConvertible`, `exemplarCharacterSet`, the three lists of ISO codes,
// `components(fromIdentifier:)` and the two language directions; and the four requirements of
// `_ObjectiveCBridgeable` as
// https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationInternationalization/Locale/Locale_ObjC.swift
// declares them.

import ObjectiveC
import FoundationEssentials
import FoundationInternationalization

extension Locale: ReferenceConvertible {
    public typealias ReferenceType = NSLocale

    public func _bridgeToObjectiveC() -> NSLocale {
        SwiftLocaleReference(locale: self)
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSLocale, result: inout Locale?) {
        result = input.locale
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSLocale, result: inout Locale?) -> Bool {
        result = input.locale
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSLocale?) -> Locale {
        var result: Locale?
        _forceBridgeFromObjectiveC(source!, result: &result)
        return result!
    }
}

extension Locale {
    @available(iOS, deprecated: 16.0)
    public static var isoLanguageCodes: [String] {
        LanguageCode.isoLanguageCodes.map(\.identifier)
    }

    @available(iOS, deprecated: 16.0)
    public static var isoRegionCodes: [String] {
        _legacyISORegionCodes
    }

    // Complete list from the public iso_region_codes golden (Locale memo, U17).
    internal static let _legacyISORegionCodes = """
        AC AD AE AF AG AI AL AM AO AQ AR AS AT AU AW AX AZ BA BB BD BE BF BG BH BI BJ BL BM BN
        BO BQ BR BS BT BV BW BY BZ CA CC CD CF CG CH CI CK CL CM CN CO CP CQ CR CU CV CW CX CY
        CZ DE DG DJ DK DM DO DZ EA EC EE EG EH ER ES ET FI FJ FK FM FO FR GA GB GD GE GF GG GH
        GI GL GM GN GP GQ GR GS GT GU GW GY HK HM HN HR HT HU IC ID IE IL IM IN IO IQ IR IS IT
        JE JM JO JP KE KG KH KI KM KN KP KR KW KY KZ LA LB LC LI LK LR LS LT LU LV LY MA MC MD
        ME MF MG MH MK ML MM MN MO MP MQ MR MS MT MU MV MW MX MY MZ NA NC NE NF NG NI NL NO NP
        NR NU NZ OM PA PE PF PG PH PK PL PM PN PR PS PT PW PY QA RE RO RS RU RW SA SB SC SD SE
        SG SH SI SJ SK SL SM SN SO SR SS ST SV SX SY SZ TA TC TD TF TG TH TJ TK TL TM TN TO TR
        TT TV TW TZ UA UG UM US UY UZ VA VC VE VG VI VN VU WF WS XK YE YT ZA ZM ZW
        """.split(whereSeparator: \.isWhitespace).map(String.init)

    @available(iOS, deprecated: 16.0)
    public static var isoCurrencyCodes: [String] {
        Currency.isoCurrencies.map(\.identifier)
    }

    @available(iOS, deprecated: 16.0)
    public static func components(fromIdentifier string: String) -> [String: String] {
        _legacyComponents(fromIdentifier: string)
    }

    internal static func _legacyComponents(fromIdentifier string: String) -> [String: String] {
        let locale = Locale(identifier: string)
        let language = Locale.Language.Components(identifier: string)
        var components: [String: String] = [:]
        components[NSLocale.Key.languageCode.rawValue] = language.languageCode?.identifier
        components[NSLocale.Key.countryCode.rawValue] = language.region?.identifier
        components[NSLocale.Key.scriptCode.rawValue] = language.script?.identifier
        components[NSLocale.Key.variantCode.rawValue] = locale.variant?.identifier

        let identifier = locale.identifier(.icu)
        if let separator = identifier.firstIndex(of: "@") {
            for entry in identifier[identifier.index(after: separator)...].split(separator: ";") {
                let pair = entry.split(separator: "=", maxSplits: 1)
                if pair.count == 2 {
                    components[String(pair[0])] = String(pair[1])
                }
            }
        }
        return components
    }

    @available(iOS, deprecated: 16.0)
    public static func characterDirection(forLanguage isoLangCode: String) -> Locale.LanguageDirection {
        Language(identifier: isoLangCode).characterDirection
    }

    @available(iOS, deprecated: 16.0)
    public static func lineDirection(forLanguage isoLangCode: String) -> Locale.LanguageDirection {
        Language(identifier: isoLangCode).lineLayoutDirection
    }
}
