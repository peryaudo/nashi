// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_shortWeekdaySymbols_custom_used_in_parse(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.shortWeekdaySymbols = ["Dy1", "Dy2", "Dy3", "Dy4", "Dy5", "Dy6", "Dy7"]
    f.dateFormat = "EEE yyyy-MM-dd"
    r.record("custom", f.date(from: "Dy3 2001-01-02")?.timeIntervalSinceReferenceDate)
    r.record("original", f.date(from: "Tue 2001-01-02")?.timeIntervalSinceReferenceDate)
}
