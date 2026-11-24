// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_add_back(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 760010400)  // 2025-01-31T10:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 767696400)  // 2025-04-30T09:00:00Z
    let dc = cal.dateComponents([.month, .day, .hour], from: start, to: end)
    let back = cal.date(byAdding: dc, to: start)
    r.record("month", dc.month)
    r.record("day", dc.day)
    r.record("hour", dc.hour)
    r.record("sameAsEnd", back == end)
}
