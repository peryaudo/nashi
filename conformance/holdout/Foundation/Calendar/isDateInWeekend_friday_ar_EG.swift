// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDateInWeekend_friday_ar_EG(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Africa/Cairo")!
    cal.locale = Locale(identifier: "ar_EG")
    let date = Date(timeIntervalSinceReferenceDate: 771508800)  // 2025-06-13T12:00:00Z
    r.record("weekend", cal.isDateInWeekend(date))
}
