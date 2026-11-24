// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_value_matches_components_variant(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 760017600)  // 2025-01-31T12:00:00Z
    let byValue = cal.date(byAdding: .month, value: 1, to: date)
    let byComponents = cal.date(byAdding: DateComponents(month: 1), to: date)
    r.record("same", byValue == byComponents)
}
