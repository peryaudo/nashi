// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateIntervalOfWeekend_agrees_with_isDateInWeekend(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771551999)  // 2025-06-13T23:59:59Z
    r.record("hasInterval", cal.dateIntervalOfWeekend(containing: date) != nil)
    r.record("inWeekend", cal.isDateInWeekend(date))
}
