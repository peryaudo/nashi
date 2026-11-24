// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextWeekend_matches_dateIntervalOfWeekend(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771336000)  // 2025-06-11T12:00:00Z
    let next = cal.nextWeekend(startingAfter: date)
    let containing = cal.dateIntervalOfWeekend(containing: Date(timeIntervalSinceReferenceDate: 771595200))
    r.record("same", next == containing)
}
