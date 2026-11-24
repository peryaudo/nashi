// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateIntervalOfWeekend_inout_friday_he_IL(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Jerusalem")!
    cal.locale = Locale(identifier: "he_IL")
    let date = Date(timeIntervalSinceReferenceDate: 771508800)  // 2025-06-13T12:00:00Z
    var start = Date(timeIntervalSinceReferenceDate: -1)
    var interval: TimeInterval = -1
    let found = cal.dateIntervalOfWeekend(containing: date, start: &start, interval: &interval)
    r.record("found", found)
    r.record("start", start.timeIntervalSinceReferenceDate)
    r.record("interval", interval)
}
