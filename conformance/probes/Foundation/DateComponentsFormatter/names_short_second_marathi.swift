// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_short_second_marathi(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "mr")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar

    for (name, style) in [("short", DateComponentsFormatter.UnitsStyle.short), ("brief", .brief)] {
        f.unitsStyle = style
        for length in 1...7 {
            var mask: NSCalendar.Unit = [.second]
            for unit in [NSCalendar.Unit.minute, .hour, .day, .weekOfMonth, .month, .year].prefix(length - 1) {
                mask.insert(unit)
            }
            f.allowedUnits = mask
            r.record(name + "_" + String(length), [0, 1, 2, 3, 5, 11, 21, 1001].map { value in
                var components = DateComponents(second: value)
                if length >= 2 { components.minute = 2 }
                if length >= 3 { components.hour = 3 }
                if length >= 4 { components.day = 4 }
                if length >= 5 { components.weekOfMonth = 2 }
                if length >= 6 { components.month = 3 }
                if length >= 7 { components.year = 1 }
                f.zeroFormattingBehavior = value == 0 ? .pad : .default
                return f.string(from: components)
            })
        }
    }
}
