// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateIntervalOfWeekend_sunday_en_IN(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    cal.locale = Locale(identifier: "en_IN")
    let date = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    let interval = cal.dateIntervalOfWeekend(containing: date)
    r.record("start", interval?.start.timeIntervalSinceReferenceDate)
    r.record("duration", interval?.duration)
}
