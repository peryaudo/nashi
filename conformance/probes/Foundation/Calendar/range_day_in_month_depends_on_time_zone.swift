// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_range_day_in_month_depends_on_time_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 762487200)  // 2025-03-01T02:00:00Z
    let range = cal.range(of: .day, in: .month, for: date)
    r.record("lower", range?.lowerBound)
    r.record("upper", range?.upperBound)
}
