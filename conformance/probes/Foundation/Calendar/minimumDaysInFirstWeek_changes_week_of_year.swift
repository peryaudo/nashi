// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_minimumDaysInFirstWeek_changes_week_of_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 631195200)  // 2021-01-01T12:00:00Z
    let before = cal.component(.weekOfYear, from: date)
    let yearBefore = cal.component(.yearForWeekOfYear, from: date)
    cal.minimumDaysInFirstWeek = 4
    r.record("before", before)
    r.record("yearBefore", yearBefore)
    r.record("after", cal.component(.weekOfYear, from: date))
    r.record("yearAfter", cal.component(.yearForWeekOfYear, from: date))
}
