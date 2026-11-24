// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_hebrew_months(_ r: Recorder) {
    var cal = Calendar(identifier: .hebrew)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 716515200)  // 2023-09-16T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 771638400)  // 2025-06-15T00:00:00Z
    let dc = cal.dateComponents([.year, .month, .day], from: start, to: end)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
}
