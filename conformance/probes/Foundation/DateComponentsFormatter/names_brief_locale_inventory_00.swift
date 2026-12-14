// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_brief_locale_inventory_00(_ r: Recorder) {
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
        "af", "ar_PS", "ber_Latn", "byn_ER", "cv_RU", "ee",
        "en_CL", "en_IL", "en_NL", "en_TR", "es_CA", "es_UY",
        "ff_Latn_GM", "fr_GA", "fur_IT", "haw_US", "io_001", "kde_TZ",
        "kpe", "lb", "mai_IN", "moh_CA", "nds_NL", "ny",
        "ps_AF", "rn", "sc_IT", "sl_SI", "st_LS", "th_TH",
        "ur", "wal", "zh_Hans",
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
