// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateIntervalOfWeekend_friday_he_IL(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Jerusalem")!
    cal.locale = Locale(identifier: "he_IL")
    let date = Date(timeIntervalSinceReferenceDate: 771508800)  // 2025-06-13T12:00:00Z
    let interval = cal.dateIntervalOfWeekend(containing: date)
    r.record("start", interval?.start.timeIntervalSinceReferenceDate)
    r.record("duration", interval?.duration)
}
