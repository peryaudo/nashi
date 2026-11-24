// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_firstWeekday_set_seven(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771336000)  // 2025-06-11T12:00:00Z
    cal.firstWeekday = 7
    r.record("firstWeekday", cal.firstWeekday)
    r.record("weekStart", cal.dateInterval(of: .weekOfYear, for: date)?.start.timeIntervalSinceReferenceDate)
}
