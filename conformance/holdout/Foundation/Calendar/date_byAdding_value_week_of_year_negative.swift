// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_value_week_of_year_negative(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757598400)  // 2025-01-03T12:00:00Z
    let result = cal.date(byAdding: .weekOfYear, value: -1, to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
