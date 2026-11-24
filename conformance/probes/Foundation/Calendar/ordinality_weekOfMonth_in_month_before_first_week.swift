// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_ordinality_weekOfMonth_in_month_before_first_week(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.minimumDaysInFirstWeek = 4
    let date = Date(timeIntervalSinceReferenceDate: 760104000)  // 2025-02-01T12:00:00Z
    r.record("ordinal", cal.ordinality(of: .weekOfMonth, in: .month, for: date))
}
