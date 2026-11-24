// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDateInWeekend_saturday_hebrew_calendar_en_US(_ r: Recorder) {
    var cal = Calendar(identifier: .hebrew)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771595200)  // 2025-06-14T12:00:00Z
    r.record("weekend", cal.isDateInWeekend(date))
}
