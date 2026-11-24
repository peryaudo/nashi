// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_week_year_boundary_us(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757252800)  // 2024-12-30T12:00:00Z
    let dc = cal.dateComponents([.weekOfYear, .yearForWeekOfYear, .weekOfMonth], from: date)
    r.record("weekOfYear", dc.weekOfYear)
    r.record("yearForWeekOfYear", dc.yearForWeekOfYear)
    r.record("weekOfMonth", dc.weekOfMonth)
}
