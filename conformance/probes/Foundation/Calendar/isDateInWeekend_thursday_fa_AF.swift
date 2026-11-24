// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDateInWeekend_thursday_fa_AF(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Kabul")!
    cal.locale = Locale(identifier: "fa_AF")
    let date = Date(timeIntervalSinceReferenceDate: 771422400)  // 2025-06-12T12:00:00Z
    r.record("weekend", cal.isDateInWeekend(date))
}
