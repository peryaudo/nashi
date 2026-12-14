// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_lists_locale_inventory_abbreviated_04(_ r: Recorder) {
    let ids = [
        "agq_CM", "ar_SO", "bez", "ca_FR", "da_DK", "el_CY",
        "en_CV", "en_JE", "en_NZ", "en_TZ", "es_CU", "es_VI",
        "ff_Latn_MR", "fr_GQ", "ga_GB", "hi", "it", "kgp_BR",
        "ks_Arab", "lij", "mer", "ms_Arab", "nez", "oc",
        "pt_BR", "ro_RO", "sd_Arab", "smn", "su_Latn_ID", "tig",
        "ur_Aran_IN", "xh", "zh_Hans_MO",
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
    let style = DateComponentsFormatter.UnitsStyle.abbreviated
    let finalCounts = [1, 2, 3]
    r.record("localeIdentifiers", ids)
    r.record("finalCounts", finalCounts)
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.referenceDate = Date(timeIntervalSinceReferenceDate: 0)
    formatter.unitsStyle = style
    for id in ids {
        calendar.locale = Locale(identifier: id)
        formatter.calendar = calendar
        for length in 2...7 {
            for start in 0...(units.count - length) {
                let fields = units[start..<(start + length)]
                formatter.allowedUnits = fields.reduce([]) { $0.union($1.1) }
                let texts = finalCounts.map { count in
                    var components = DateComponents()
                    for (index, field) in fields.enumerated() {
                        components[keyPath: field.2] = index == length - 1 ? count : 3
                    }
                    return formatter.string(from: components)
                }
                let key = id + "/" + fields.map { $0.0 }.joined(separator: "-")
                r.record(key, texts)
            }
        }
    }
}
