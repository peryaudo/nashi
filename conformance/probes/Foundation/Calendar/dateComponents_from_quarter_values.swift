// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_quarter_values(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 784900800)  // 2025-11-15T12:00:00Z
    let dc = cal.dateComponents([.quarter, .month], from: date)
    r.record("quarter", dc.quarter)
    r.record("month", dc.month)
}
