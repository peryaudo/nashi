// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateIntervalOfWeekend_saturday_fr_FR(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    cal.locale = Locale(identifier: "fr_FR")
    let date = Date(timeIntervalSinceReferenceDate: 771588000)  // 2025-06-14T10:00:00Z
    let interval = cal.dateIntervalOfWeekend(containing: date)
    r.record("start", interval?.start.timeIntervalSinceReferenceDate)
    r.record("duration", interval?.duration)
}
