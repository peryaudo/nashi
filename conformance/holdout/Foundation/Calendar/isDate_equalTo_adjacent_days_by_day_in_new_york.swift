// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_adjacent_days_by_day_in_new_york(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771649200)  // 2025-06-15T03:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771656400)  // 2025-06-15T05:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .day))
}
