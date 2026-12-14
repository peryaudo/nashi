// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_brief_locale_inventory_22(_ r: Recorder) {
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
        "ar_IL", "az_Latn_AZ", "br", "ckb_IQ", "dua", "en_BM",
        "en_GH", "en_MS", "en_SI", "es_419", "es_NI", "ff_Adlm_LR",
        "fr_CA", "fr_SC", "gu_IN", "id", "ka_GE", "kn_IN",
        "kxv_Latn", "lu", "ml", "mzn_IR", "nqo", "pa_Guru_IN",
        "rej", "saq", "shi_Tfng_MA", "sr_Cyrl_XK", "ta_MY", "tt",
        "vi", "yue_Hans",
    ]
    r.record("counts", counts)
    r.record("localeIdentifiers", ids)
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.unitsStyle = .brief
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
