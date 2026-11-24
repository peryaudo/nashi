// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_before_gregorian_reform(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: -13198248000)  // 1582-10-07T12:00:00Z
    let dc = cal.dateComponents([.year, .month, .day, .weekday], from: date)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
    r.record("weekday", dc.weekday)
}
