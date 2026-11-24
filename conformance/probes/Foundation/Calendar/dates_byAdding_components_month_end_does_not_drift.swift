// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byAdding_components_month_end_does_not_drift(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 760017600)  // 2025-01-31T12:00:00Z
    let sequence = cal.dates(byAdding: DateComponents(month: 1), startingAt: date)
    var times: [Double] = []
    for found in sequence.prefix(4) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
