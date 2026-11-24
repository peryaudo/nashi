// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_minute_wrapping(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771723000)  // 2025-06-15T23:30:00Z
    let result = cal.date(byAdding: DateComponents(minute: 45), to: date, wrappingComponents: true)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
