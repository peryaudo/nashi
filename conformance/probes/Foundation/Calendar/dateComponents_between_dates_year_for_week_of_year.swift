// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_year_for_week_of_year(_ r: Recorder) {
    var cal = Calendar(identifier: .iso8601)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 757209600)  // 2024-12-30T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 789264000)  // 2026-01-05T00:00:00Z
    let dc = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: start, to: end)
    r.record("yearForWeekOfYear", dc.yearForWeekOfYear)
    r.record("weekOfYear", dc.weekOfYear)
}
