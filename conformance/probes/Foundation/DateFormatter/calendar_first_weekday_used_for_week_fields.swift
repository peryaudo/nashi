// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_first_weekday_used_for_week_fields(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    var custom = calendar
    custom.firstWeekday = 2
    custom.minimumDaysInFirstWeek = 4
    f.dateFormat = "YYYY|ww|e"
    let date = Date(timeIntervalSinceReferenceDate: 126273600)  // 2005-01-01T12:00:00Z
    let before = f.string(from: date)
    f.calendar = custom
    r.record("before", before)
    r.record("after", f.string(from: date))
}
