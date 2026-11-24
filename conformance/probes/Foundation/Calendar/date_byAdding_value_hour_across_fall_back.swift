// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_value_hour_across_fall_back(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 783754200)  // 2025-11-02T05:30:00Z
    let result = cal.date(byAdding: .hour, value: 1, to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
