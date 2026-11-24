// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_week_based(_ r: Recorder) {
    var cal = Calendar(identifier: .iso8601)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let result = cal.date(from: DateComponents(weekday: 2, weekOfYear: 1, yearForWeekOfYear: 2025))
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
