// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateIntervalOfWeekend_inout_tuesday_leaves_arguments(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771854400)  // 2025-06-17T12:00:00Z
    var start = Date(timeIntervalSinceReferenceDate: -1)
    var interval: TimeInterval = -1
    let found = cal.dateIntervalOfWeekend(containing: date, start: &start, interval: &interval)
    r.record("found", found)
    r.record("start", start.timeIntervalSinceReferenceDate)
    r.record("interval", interval)
}
