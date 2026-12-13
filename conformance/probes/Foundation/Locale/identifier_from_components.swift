// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_identifier_from_components(_ r: Recorder) {
    let dicts: [[String: String]] = [
        ["kCFLocaleLanguageCodeKey": "en"],
        ["kCFLocaleLanguageCodeKey": "en", "kCFLocaleCountryCodeKey": "US"],
        ["kCFLocaleLanguageCodeKey": "zh", "kCFLocaleScriptCodeKey": "Hant", "kCFLocaleCountryCodeKey": "HK"],
        ["kCFLocaleLanguageCodeKey": "en", "kCFLocaleCountryCodeKey": "US", "kCFLocaleVariantCodeKey": "POSIX"],
        ["kCFLocaleLanguageCodeKey": "en", "kCFLocaleCountryCodeKey": "US", "calendar": "japanese"],
        ["kCFLocaleLanguageCodeKey": "en", "kCFLocaleCalendarIdentifierKey": "japanese"],
        ["language": "en", "country": "US"],
        [:],
    ]
    for (i, d) in dicts.enumerated() {
        r.record("d\(i)", [Locale.identifier(fromComponents: d), NSLocale.localeIdentifier(fromComponents: d)])
    }
    r.record("roundTrip", Locale.identifier(fromComponents: Locale.components(fromIdentifier: "en_US@calendar=japanese")))
}
