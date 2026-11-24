// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_reference_date(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 0)
    let dc = cal.dateComponents([.year, .month, .day, .hour, .weekday], from: date)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
    r.record("hour", dc.hour)
    r.record("weekday", dc.weekday)
}
