// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_week_based_sunday_first(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let result = cal.date(from: DateComponents(weekday: 1, weekOfYear: 10, yearForWeekOfYear: 2025))
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
