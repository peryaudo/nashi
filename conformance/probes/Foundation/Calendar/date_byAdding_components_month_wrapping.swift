// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_month_wrapping(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 787492800)  // 2025-12-15T12:00:00Z
    let result = cal.date(byAdding: DateComponents(month: 2), to: date, wrappingComponents: true)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
