// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_minimumDaysInFirstWeek_seven_week_of_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757598400)  // 2025-01-03T12:00:00Z
    cal.minimumDaysInFirstWeek = 7
    r.record("minimumDays", cal.minimumDaysInFirstWeek)
    r.record("week", cal.component(.weekOfYear, from: date))
    r.record("year", cal.component(.yearForWeekOfYear, from: date))
}
