// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_brief_locale_inventory_28(_ r: Recorder) {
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
        "ar_LY", "be_BY", "bs_Cyrl_BA", "cst", "dz", "en_CA",
        "en_HK", "en_MY", "en_TC", "es_BQ", "es_SV", "ff_Latn",
        "fr_CM", "fr_VU", "ha_GH", "ii", "kam_KE", "kok_Deva",
        "ky", "luy_KE", "mni_Beng_IN", "nd", "nus", "pqm_CA",
        "rhg_Rohg_BD", "sat_Olck_IN", "sju", "ss", "teo_UG", "ug",
        "wa", "za_CN",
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
