// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_range_year_in_month_is_invalid(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 773064000)  // 2025-07-01T12:00:00Z
    let range = cal.range(of: .year, in: .month, for: date)
    r.record("lower", range?.lowerBound)
    r.record("upper", range?.upperBound)
}
