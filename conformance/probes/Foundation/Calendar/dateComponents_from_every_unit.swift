// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_every_unit(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let dc = cal.dateComponents([.era, .year, .month, .day, .hour, .minute, .second, .nanosecond, .weekday, .weekdayOrdinal, .quarter, .weekOfMonth, .weekOfYear, .yearForWeekOfYear, .dayOfYear], from: date)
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
