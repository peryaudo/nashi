// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_era_and_quarter(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 783648000)  // 2025-11-01T00:00:00Z
    let dc = cal.dateComponents([.era, .quarter, .month], from: start, to: end)
    r.record("era", dc.era)
    r.record("quarter", dc.quarter)
    r.record("month", dc.month)
}
