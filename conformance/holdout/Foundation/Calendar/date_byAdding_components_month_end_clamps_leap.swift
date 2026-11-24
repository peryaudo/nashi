// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_month_end_clamps_leap(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 728395200)  // 2024-01-31T12:00:00Z
    let result = cal.date(byAdding: DateComponents(month: 1), to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
