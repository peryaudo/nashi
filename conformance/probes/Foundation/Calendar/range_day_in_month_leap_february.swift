// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_range_day_in_month_leap_february(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 729259200)  // 2024-02-10T12:00:00Z
    let range = cal.range(of: .day, in: .month, for: date)
    r.record("lower", range?.lowerBound)
    r.record("upper", range?.upperBound)
}
