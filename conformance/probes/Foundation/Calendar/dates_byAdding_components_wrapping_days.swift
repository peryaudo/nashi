// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byAdding_components_wrapping_days(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 759931200)  // 2025-01-30T12:00:00Z
    let sequence = cal.dates(byAdding: DateComponents(day: 1), startingAt: date, wrappingComponents: true)
    var times: [Double] = []
    for found in sequence.prefix(3) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
