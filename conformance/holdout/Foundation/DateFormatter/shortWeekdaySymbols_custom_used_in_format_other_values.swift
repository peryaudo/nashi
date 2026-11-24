// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_shortWeekdaySymbols_custom_used_in_format_other_values(_ r: Recorder) {
    let locale = Locale(identifier: "en_GB")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.shortWeekdaySymbols = ["DayA", "DayB", "DayC", "DayD", "DayE", "DayF", "DayG"]
    f.dateFormat = "EEE"
    let date = Date(timeIntervalSinceReferenceDate: -31665600)  // 1999-12-31T12:00:00Z
    r.record("symbols", f.shortWeekdaySymbols)
    r.record("string", f.string(from: date))
}
