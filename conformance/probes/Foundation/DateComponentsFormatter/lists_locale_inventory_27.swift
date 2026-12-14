// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_lists_locale_inventory_27(_ r: Recorder) {
    let ids = [
        "ar_LB", "be", "bs_Cyrl", "cs_CZ", "dyo_SN", "en_BZ",
        "en_GY", "en_MX", "en_SZ", "es_BO", "es_PY", "ff_Adlm_SN",
        "fr_CI", "fr_TN", "ha", "ig_NG", "kam", "kok",
        "kxv_Telu_IN", "luy", "mni_Beng", "nb_SJ", "nso_ZA", "pqm",
        "rhg_Rohg", "sat_Olck", "sje", "sr_Latn_XK", "teo_KE", "tzm_MA",
        "vun_TZ", "za",
    ]
    let units: [(String, NSCalendar.Unit, WritableKeyPath<DateComponents, Int?>)] = [
        ("year", .year, \DateComponents.year),
        ("month", .month, \DateComponents.month),
        ("weekOfMonth", .weekOfMonth, \DateComponents.weekOfMonth),
        ("day", .day, \DateComponents.day),
        ("hour", .hour, \DateComponents.hour),
        ("minute", .minute, \DateComponents.minute),
        ("second", .second, \DateComponents.second),
    ]
    let styles: [(String, DateComponentsFormatter.UnitsStyle)] = [
        ("brief", .brief), ("short", .short),
    ]
    let finalCounts = [1, 2, 3]
    r.record("localeIdentifiers", ids)
    r.record("finalCounts", finalCounts)
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.referenceDate = Date(timeIntervalSinceReferenceDate: 0)
    for id in ids {
        calendar.locale = Locale(identifier: id)
        formatter.calendar = calendar
        for (styleName, style) in styles {
            formatter.unitsStyle = style
            for length in 2...4 {
                for start in 0...(units.count - length) {
                    let fields = units[start..<(start + length)]
                    let masks = fields.map { $0.1 }
                    formatter.allowedUnits = masks.reduce([]) { $0.union($1) }
                    let texts = finalCounts.map { count in
                        var components = DateComponents()
                        for (index, field) in fields.enumerated() {
                            components[keyPath: field.2] = index == length - 1 ? count : 3
                        }
                        return formatter.string(from: components)
                    }
                    let key = id + "/" + styleName + "/" + fields.map { $0.0 }.joined(separator: "-")
                    r.record(key, texts)
                }
            }
        }
    }
}
