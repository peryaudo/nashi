// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_lists_locale_inventory_20(_ r: Recorder) {
    let ids = [
        "ar_EH", "az_Cyrl_AZ", "bo_CN", "cic_US", "dsb", "en_BG",
        "en_GD", "en_MO", "en_SG", "es", "es_LC", "ff_Adlm_GN",
        "fr_BJ", "fr_RE", "gsw_LI", "ia", "jv_ID", "km_KH",
        "kxv_Deva", "lt", "mk", "myv_RU", "nnp_IN", "pa_Aran_PK",
        "raj", "sah", "shi_Latn_MA", "sr_Cyrl_ME", "ta_IN", "ts",
        "vec", "yrl_VE",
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
