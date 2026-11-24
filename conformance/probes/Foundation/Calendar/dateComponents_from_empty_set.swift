// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_empty_set(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let dc = cal.dateComponents([], from: date)
    r.record("year", dc.year)
    r.record("day", dc.day)
    r.record("hour", dc.hour)
    r.record("isLeapMonth", dc.isLeapMonth)
    r.record("hasCalendar", dc.calendar != nil)
    r.record("hasTimeZone", dc.timeZone != nil)
}
