// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_range_weekOfYear_in_year_iso8601(_ r: Recorder) {
    var cal = Calendar(identifier: .iso8601)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 804600000)  // 2026-07-01T12:00:00Z
    let range = cal.range(of: .weekOfYear, in: .year, for: date)
    r.record("lower", range?.lowerBound)
    r.record("upper", range?.upperBound)
}
