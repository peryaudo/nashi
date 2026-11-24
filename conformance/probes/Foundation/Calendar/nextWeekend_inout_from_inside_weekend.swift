// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextWeekend_inout_from_inside_weekend(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771595200)  // 2025-06-14T12:00:00Z
    var start = Date(timeIntervalSinceReferenceDate: -1)
    var interval: TimeInterval = -1
    let found = cal.nextWeekend(startingAfter: date, start: &start, interval: &interval)
    r.record("found", found)
    r.record("start", start.timeIntervalSinceReferenceDate)
    r.record("interval", interval)
}
