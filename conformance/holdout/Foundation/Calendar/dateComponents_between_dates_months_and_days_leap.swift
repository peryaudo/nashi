// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_months_and_days_leap(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 728352000)  // 2024-01-31T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 730944000)  // 2024-03-01T00:00:00Z
    let dc = cal.dateComponents([.month, .day], from: start, to: end)
    r.record("month", dc.month)
    r.record("day", dc.day)
}
