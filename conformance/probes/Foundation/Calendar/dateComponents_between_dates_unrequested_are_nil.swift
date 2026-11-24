// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_unrequested_are_nil(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 762480000)  // 2025-03-01T00:00:00Z
    let dc = cal.dateComponents([.day], from: start, to: end)
    r.record("day", dc.day)
    r.record("month", dc.month)
    r.record("hour", dc.hour)
    r.record("hasCalendar", dc.calendar != nil)
}
