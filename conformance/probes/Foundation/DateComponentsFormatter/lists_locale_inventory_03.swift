// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_lists_locale_inventory_03(_ r: Recorder) {
    let ids = [
        "agq", "ar_SD", "ber_Tfng_MA", "ca_ES", "da", "el",
        "en_CO", "en_IO", "en_NU", "en_TW", "es_CR", "es_VG",
        "ff_Latn_LR", "fr_GP", "ga", "he_IL", "isc", "kgp",
        "ks", "lg_UG", "mas_TZ", "ms", "ne_NP", "nyn_UG",
        "pt_AO", "ro_MD", "sd", "sm_WS", "su_Latn", "ti_ET",
        "ur_Arab_PK", "wo_SN", "zh_Hans_JP",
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
