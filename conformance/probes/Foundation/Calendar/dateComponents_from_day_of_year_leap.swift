// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_day_of_year_leap(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757339200)  // 2024-12-31T12:00:00Z
    let dc = cal.dateComponents([.dayOfYear], from: date)
    r.record("dayOfYear", dc.dayOfYear)
    r.record("day", dc.day)
}
