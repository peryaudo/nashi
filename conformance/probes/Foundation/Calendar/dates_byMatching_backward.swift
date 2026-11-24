// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byMatching_backward(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let sequence = cal.dates(byMatching: DateComponents(minute: 27), startingAt: date, direction: .backward)
    var times: [Double] = []
    for found in sequence.prefix(3) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
