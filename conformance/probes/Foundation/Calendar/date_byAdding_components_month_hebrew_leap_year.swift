// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_month_hebrew_leap_year(_ r: Recorder) {
    var cal = Calendar(identifier: .hebrew)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 729691200)  // 2024-02-15T12:00:00Z
    let result = cal.date(byAdding: DateComponents(month: 1), to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
