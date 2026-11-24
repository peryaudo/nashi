// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_week_of_month_and_weekday(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 759024000)  // 2025-01-20T00:00:00Z
    let dc = cal.dateComponents([.weekOfMonth, .weekday], from: start, to: end)
    r.record("weekOfMonth", dc.weekOfMonth)
    r.record("weekday", dc.weekday)
}
