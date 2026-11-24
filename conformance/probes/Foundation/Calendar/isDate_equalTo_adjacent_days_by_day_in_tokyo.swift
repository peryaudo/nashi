// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_adjacent_days_by_day_in_tokyo(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771688800)  // 2025-06-15T14:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771696000)  // 2025-06-15T16:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .day))
}
