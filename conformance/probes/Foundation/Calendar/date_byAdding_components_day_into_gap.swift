// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_day_into_gap(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763111800)  // 2025-03-08T07:30:00Z
    let result = cal.date(byAdding: DateComponents(day: 1), to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
