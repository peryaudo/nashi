// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_months_from_month_end(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 759974400)  // 2025-01-31T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 762393600)  // 2025-02-28T00:00:00Z
    let dc = cal.dateComponents([.month], from: start, to: end)
    r.record("month", dc.month)
}
