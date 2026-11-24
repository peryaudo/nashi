// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byMatching_nanosecond_requested(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771685200)  // 2025-06-15T13:00:00Z
    let sequence = cal.dates(byMatching: DateComponents(second: 0, nanosecond: 500_000_000), startingAt: date)
    var times: [Double] = []
    for found in sequence.prefix(2) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
