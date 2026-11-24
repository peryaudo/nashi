// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_calendar_requested(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let dc = cal.dateComponents([.calendar, .day], from: date)
    r.record("hasCalendar", dc.calendar != nil)
    r.record("calendarEqual", dc.calendar == cal)
    r.record("hasTimeZone", dc.timeZone != nil)
    r.record("day", dc.day)
}
