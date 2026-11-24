// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_is_leap_month_requested_gregorian(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    let dc = cal.dateComponents([.month, .isLeapMonth], from: date)
    r.record("month", dc.month)
    r.record("isLeapMonth", dc.isLeapMonth)
}
