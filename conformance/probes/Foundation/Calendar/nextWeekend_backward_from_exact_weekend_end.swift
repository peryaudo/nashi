// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextWeekend_backward_from_exact_weekend_end(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771724800)  // 2025-06-16T00:00:00Z
    let interval = cal.nextWeekend(startingAfter: date, direction: .backward)
    r.record("start", interval?.start.timeIntervalSinceReferenceDate)
    r.record("duration", interval?.duration)
}
