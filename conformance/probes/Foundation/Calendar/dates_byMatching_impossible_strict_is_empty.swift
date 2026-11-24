// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byMatching_impossible_strict_is_empty(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    let sequence = cal.dates(byMatching: DateComponents(month: 2, day: 30), startingAt: date, matchingPolicy: .strict)
    var times: [Double] = []
    for found in sequence.prefix(3) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
