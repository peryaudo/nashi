// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDateInWeekend_friday_fa_IR(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Tehran")!
    cal.locale = Locale(identifier: "fa_IR")
    let date = Date(timeIntervalSinceReferenceDate: 771508800)  // 2025-06-13T12:00:00Z
    r.record("weekend", cal.isDateInWeekend(date))
}
