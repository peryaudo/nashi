// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_minimumDaysInFirstWeek_changes_week_of_month(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 760104000)  // 2025-02-01T12:00:00Z
    let before = cal.component(.weekOfMonth, from: date)
    cal.minimumDaysInFirstWeek = 4
    r.record("before", before)
    r.record("after", cal.component(.weekOfMonth, from: date))
}
