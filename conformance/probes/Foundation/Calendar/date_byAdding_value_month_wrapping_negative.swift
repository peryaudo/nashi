// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_value_month_wrapping_negative(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let result = cal.date(byAdding: .month, value: -2, to: date, wrappingComponents: true)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
