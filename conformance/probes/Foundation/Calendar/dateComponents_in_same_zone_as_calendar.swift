// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_in_same_zone_as_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771683696)  // 2025-06-15T12:34:56Z
    let dc = cal.dateComponents(in: TimeZone(identifier: "UTC")!, from: date)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
    r.record("hour", dc.hour)
    r.record("minute", dc.minute)
    r.record("second", dc.second)
    r.record("nanosecond", dc.nanosecond)
}
