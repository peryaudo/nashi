// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byMatching_start_already_matches(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771670800)  // 2025-06-15T09:00:00Z
    let sequence = cal.dates(byMatching: DateComponents(hour: 9), startingAt: date)
    var times: [Double] = []
    for found in sequence.prefix(2) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
