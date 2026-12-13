// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_object_for_key(_ r: Recorder) {
    let l = NSLocale(localeIdentifier: "en_US")
    let keys: [(String, NSLocale.Key)] = [("identifier", .identifier), ("languageCode", .languageCode), ("countryCode", .countryCode), ("scriptCode", .scriptCode), ("variantCode", .variantCode), ("calendar", .calendar), ("collationIdentifier", .collationIdentifier), ("usesMetricSystem", .usesMetricSystem), ("measurementSystem", .measurementSystem), ("decimalSeparator", .decimalSeparator), ("groupingSeparator", .groupingSeparator), ("currencySymbol", .currencySymbol), ("currencyCode", .currencyCode), ("collatorIdentifier", .collatorIdentifier), ("quotationBegin", .quotationBeginDelimiterKey), ("exemplarCharacterSet", .exemplarCharacterSet)]
    for (n, k) in keys {
        let v = l.object(forKey: k)
        let kind: String
        if v == nil { kind = "nil" } else if v is String { kind = "String:" + (v as! String) } else if v is Calendar { kind = "Calendar" } else if v is CharacterSet { kind = "CharacterSet" } else if let b = v as? Bool { kind = "Bool:\(b)" } else { kind = "other" }
        r.record(n, kind)
    }
    r.record("customKey", l.object(forKey: NSLocale.Key(rawValue: "nonsense")) == nil)
    r.record("rawKey", "\(l.object(forKey: NSLocale.Key(rawValue: "kCFLocaleLanguageCodeKey")) ?? "nil")")
}
