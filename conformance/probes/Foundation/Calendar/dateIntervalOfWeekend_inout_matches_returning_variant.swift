// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateIntervalOfWeekend_inout_matches_returning_variant(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    var start = Date(timeIntervalSinceReferenceDate: -1)
    var interval: TimeInterval = -1
    let found = cal.dateIntervalOfWeekend(containing: date, start: &start, interval: &interval)
    let returned = cal.dateIntervalOfWeekend(containing: date)
    r.record("found", found)
    r.record("sameStart", returned?.start == start)
    r.record("sameDuration", returned?.duration == interval)
}
