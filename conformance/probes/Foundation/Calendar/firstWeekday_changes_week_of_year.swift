// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_firstWeekday_changes_week_of_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757771200)  // 2025-01-05T12:00:00Z
    let before = cal.component(.weekOfYear, from: date)
    cal.firstWeekday = 2
    r.record("before", before)
    r.record("after", cal.component(.weekOfYear, from: date))
}
