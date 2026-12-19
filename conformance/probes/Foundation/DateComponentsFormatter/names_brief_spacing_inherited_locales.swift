// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_brief_spacing_inherited_locales(_ r: Recorder) {
    let counts = [0, 1, 2, 3, 11, 100, 1_000_000]
    let units: [(String, NSCalendar.Unit, WritableKeyPath<DateComponents, Int?>)] = [
        ("year", .year, \DateComponents.year),
        ("month", .month, \DateComponents.month),
        ("weekOfMonth", .weekOfMonth, \DateComponents.weekOfMonth),
        ("day", .day, \DateComponents.day),
        ("hour", .hour, \DateComponents.hour),
        ("minute", .minute, \DateComponents.minute),
        ("second", .second, \DateComponents.second),
    ]
    r.record("counts", counts)
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    for locale in ["es_AU", "en_Latn_US"] {
        calendar.locale = Locale(identifier: locale)
        formatter.calendar = calendar
        for (name, unit, path) in units {
            formatter.allowedUnits = unit
            for (styleName, style) in [("brief", DateComponentsFormatter.UnitsStyle.brief), ("short", .short)] {
                formatter.unitsStyle = style
                let texts = counts.map { count in
                    var components = DateComponents()
                    components[keyPath: path] = count
                    return formatter.string(from: components)
                }
                r.record(locale + "/" + name + "/" + styleName, texts)
            }
        }
    }
}
