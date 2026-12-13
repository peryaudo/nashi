// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_display_name_for_key(_ r: Recorder) {
    let l = NSLocale(localeIdentifier: "en_US")
    let pairs: [(String, NSLocale.Key, Any)] = [
        ("identifier", .identifier, "fr_FR"), ("languageCode", .languageCode, "fr"), ("countryCode", .countryCode, "FR"),
        ("scriptCode", .scriptCode, "Hant"), ("variantCode", .variantCode, "POSIX"), ("currencyCode", .currencyCode, "EUR"),
        ("currencySymbol", .currencySymbol, "EUR"), ("calendar", .calendar, Calendar(identifier: .buddhist)),
        ("calendarString", .calendar, "buddhist"), ("collationIdentifier", .collationIdentifier, "phonebook"),
        ("collatorIdentifier", .collatorIdentifier, "phonebook"), ("measurementSystem", .measurementSystem, "Metric"),
        ("decimalSeparator", .decimalSeparator, "."), ("groupingSeparator", .groupingSeparator, ","),
        ("usesMetricSystem", .usesMetricSystem, true), ("exemplarCharacterSet", .exemplarCharacterSet, CharacterSet.letters),
        ("quotationBegin", .quotationBeginDelimiterKey, "\""), ("languageCodeInt", .languageCode, 5), ("calendarWrongType", .calendar, 7),
    ]
    for (n, k, v) in pairs {
        r.record(n, l.displayName(forKey: k, value: v))
    }
}
