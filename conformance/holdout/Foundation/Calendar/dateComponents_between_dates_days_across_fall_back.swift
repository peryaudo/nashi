// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_days_across_fall_back(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 783705600)  // 2025-11-01T16:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 783795600)  // 2025-11-02T17:00:00Z
    let dc = cal.dateComponents([.day, .hour], from: start, to: end)
    r.record("day", dc.day)
    r.record("hour", dc.hour)
}
