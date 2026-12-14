// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_brief_locale_inventory_08(_ r: Recorder) {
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
        "ak_GH", "ar_TN", "bgc", "ccp_IN", "de", "en_150",
        "en_DE", "en_KI", "en_PL", "en_US", "es_EA", "eu_ES",
        "ff_Latn_SN", "fr_MA", "gd", "hmn", "it_VA", "ki_KE",
        "ks_Deva_IN", "lmo", "mg", "ms_ID", "nl_BQ", "om_ET",
        "pt_GQ", "ru_BY", "se", "so", "sv_SE", "tn",
        "uz_Arab_AF", "xog", "zh_Hant_CN",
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
