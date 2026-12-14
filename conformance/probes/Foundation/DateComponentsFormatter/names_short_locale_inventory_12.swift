// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_short_locale_inventory_12(_ r: Recorder) {
    let counts = Array(0...25) + [99, 100, 101, 102, 103, 111, 1_000_000, 2_000_000]
    let units: [(String, NSCalendar.Unit, WritableKeyPath<DateComponents, Int?>)] = [
        ("year", .year, \DateComponents.year),
        ("month", .month, \DateComponents.month),
        ("weekOfMonth", .weekOfMonth, \DateComponents.weekOfMonth),
        ("day", .day, \DateComponents.day),
        ("hour", .hour, \DateComponents.hour),
        ("minute", .minute, \DateComponents.minute),
        ("second", .second, \DateComponents.second),
    ]
    let ids = [
        "apw_US", "as", "blo", "ceb_PH", "de_DE", "en_AL",
        "en_EE", "en_LC", "en_PW", "en_VI", "es_GQ", "fa_AF",
        "fil_PH", "fr_ML", "gez_ET", "hr_HR", "ja_JP", "kk_KZ",
        "ksf_CM", "ln_CD", "mgo", "mt_MT", "nl_SX", "os",
        "pt_MZ", "ru_RU", "seh", "so_SO", "sw_TZ", "to_TO",
        "uz_Latn_UZ", "yi", "zh_Hant_MY",
    ]
    r.record("counts", counts)
    r.record("localeIdentifiers", ids)
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.unitsStyle = .short
    for id in ids {
        calendar.locale = Locale(identifier: id)
        formatter.calendar = calendar
        for (name, unit, path) in units {
            formatter.allowedUnits = unit
            let texts = counts.map { count in
                var components = DateComponents()
                components[keyPath: path] = count
                return formatter.string(from: components)
            }
            r.record(id + "/" + name, texts)
        }
    }
}
