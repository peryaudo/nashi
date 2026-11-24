// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byMatching_range_ends_sequence_weekdays(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 770428800)  // 2025-06-01T00:00:00Z
    let lower = Date(timeIntervalSinceReferenceDate: 770428800)  // 2025-06-01T00:00:00Z
    let upper = Date(timeIntervalSinceReferenceDate: 772070400)  // 2025-06-20T00:00:00Z
    let sequence = cal.dates(byMatching: DateComponents(weekday: 2), startingAt: date, in: lower..<upper)
    var times: [Double] = []
    for found in sequence.prefix(10) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
