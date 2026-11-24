// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_value_month_then_back_is_not_identity(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 760017600)  // 2025-01-31T12:00:00Z
    let result = cal.date(byAdding: .month, value: 1, to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
