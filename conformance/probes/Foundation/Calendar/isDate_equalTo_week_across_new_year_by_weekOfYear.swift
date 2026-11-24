// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_week_across_new_year_by_weekOfYear(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 757339200)  // 2024-12-31T12:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 757425600)  // 2025-01-01T12:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .weekOfYear))
}
