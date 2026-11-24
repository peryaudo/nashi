// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_seconds_carry(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771724740)  // 2025-06-15T23:59:00Z
    let result = cal.date(byAdding: DateComponents(second: 90), to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
