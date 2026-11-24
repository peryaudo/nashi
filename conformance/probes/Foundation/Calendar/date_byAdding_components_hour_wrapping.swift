// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_hour_wrapping(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771721800)  // 2025-06-15T23:10:00Z
    let result = cal.date(byAdding: DateComponents(hour: 3), to: date, wrappingComponents: true)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
