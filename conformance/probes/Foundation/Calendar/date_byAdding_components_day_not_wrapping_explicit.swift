// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_day_not_wrapping_explicit(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 760017600)  // 2025-01-31T12:00:00Z
    let result = cal.date(byAdding: DateComponents(day: 1), to: date, wrappingComponents: false)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
