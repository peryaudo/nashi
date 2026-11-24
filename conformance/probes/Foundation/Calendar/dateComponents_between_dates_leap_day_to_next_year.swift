// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_leap_day_to_next_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 730857600)  // 2024-02-29T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 762393600)  // 2025-02-28T00:00:00Z
    let dc = cal.dateComponents([.year, .day], from: start, to: end)
    r.record("year", dc.year)
    r.record("day", dc.day)
}
