// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_range_month_in_year_hebrew_leap(_ r: Recorder) {
    var cal = Calendar(identifier: .hebrew)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 730987200)  // 2024-03-01T12:00:00Z
    let range = cal.range(of: .month, in: .year, for: date)
    r.record("lower", range?.lowerBound)
    r.record("upper", range?.upperBound)
}
