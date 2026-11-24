// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_years_one_day_short(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 613872000)  // 2020-06-15T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 771552000)  // 2025-06-14T00:00:00Z
    let dc = cal.dateComponents([.year, .month, .day], from: start, to: end)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
}
