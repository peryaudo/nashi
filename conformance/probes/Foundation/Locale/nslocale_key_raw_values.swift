// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_key_raw_values(_ r: Recorder) {
    let keys: [(String, NSLocale.Key)] = [("identifier", .identifier), ("languageCode", .languageCode), ("countryCode", .countryCode), ("scriptCode", .scriptCode), ("variantCode", .variantCode), ("exemplarCharacterSet", .exemplarCharacterSet), ("calendar", .calendar), ("collationIdentifier", .collationIdentifier), ("usesMetricSystem", .usesMetricSystem), ("measurementSystem", .measurementSystem), ("decimalSeparator", .decimalSeparator), ("groupingSeparator", .groupingSeparator), ("currencySymbol", .currencySymbol), ("currencyCode", .currencyCode), ("collatorIdentifier", .collatorIdentifier), ("quotationBegin", .quotationBeginDelimiterKey), ("quotationEnd", .quotationEndDelimiterKey), ("altQuotationBegin", .alternateQuotationBeginDelimiterKey), ("altQuotationEnd", .alternateQuotationEndDelimiterKey)]
    for (n, k) in keys { r.record(n, k.rawValue) }
    r.record("customEqual", NSLocale.Key(rawValue: "kCFLocaleLanguageCodeKey") == NSLocale.Key.languageCode)
    r.record("customHash", NSLocale.Key(rawValue: "kCFLocaleLanguageCodeKey").hashValue == NSLocale.Key.languageCode.hashValue)
    r.record("different", NSLocale.Key.languageCode == NSLocale.Key.countryCode)
}
