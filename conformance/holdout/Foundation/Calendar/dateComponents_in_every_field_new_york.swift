// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_in_every_field_new_york(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757393200)  // 2025-01-01T03:00:00Z
    let dc = cal.dateComponents(in: TimeZone(identifier: "America/New_York")!, from: date)
    r.record("era", dc.era)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
    r.record("hour", dc.hour)
    r.record("minute", dc.minute)
    r.record("second", dc.second)
    r.record("nanosecond", dc.nanosecond)
    r.record("weekday", dc.weekday)
    r.record("weekdayOrdinal", dc.weekdayOrdinal)
    r.record("quarter", dc.quarter)
    r.record("weekOfMonth", dc.weekOfMonth)
    r.record("weekOfYear", dc.weekOfYear)
    r.record("yearForWeekOfYear", dc.yearForWeekOfYear)
    r.record("dayOfYear", dc.dayOfYear)
    r.record("isLeapMonth", dc.isLeapMonth)
}
