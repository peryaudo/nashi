// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byAdding_value_range_ends_sequence_months(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 758592000)  // 2025-01-15T00:00:00Z
    let lower = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    let upper = Date(timeIntervalSinceReferenceDate: 765158400)  // 2025-04-01T00:00:00Z
    let sequence = cal.dates(byAdding: .month, value: 1, startingAt: date, in: lower..<upper)
    var times: [Double] = []
    for found in sequence.prefix(10) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
