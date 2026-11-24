// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_firstWeekday_changes_week_interval(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771336000)  // 2025-06-11T12:00:00Z
    let before = cal.dateInterval(of: .weekOfYear, for: date)
    cal.firstWeekday = 2
    let after = cal.dateInterval(of: .weekOfYear, for: date)
    r.record("before", before?.start.timeIntervalSinceReferenceDate)
    r.record("after", after?.start.timeIntervalSinceReferenceDate)
}
