// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byAdding_components_range_ends_sequence_hours(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771642000)  // 2025-06-15T01:00:00Z
    let lower = Date(timeIntervalSinceReferenceDate: 771638400)  // 2025-06-15T00:00:00Z
    let upper = Date(timeIntervalSinceReferenceDate: 771724800)  // 2025-06-16T00:00:00Z
    let sequence = cal.dates(byAdding: DateComponents(hour: 6), startingAt: date, in: lower..<upper)
    var times: [Double] = []
    for found in sequence.prefix(10) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
