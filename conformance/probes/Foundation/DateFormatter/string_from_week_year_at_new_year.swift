// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_week_year_at_new_year(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy|YYYY|ww|e"
    // A Sunday three days before 1 January: the calendar year is still 2013, and whether the
    // week-based year is already 2014 depends on the week rules in force.
    let date = Date(timeIntervalSinceReferenceDate: 410011200)  // 2013-12-29T12:00:00Z
    r.record("string", f.string(from: date))
}
