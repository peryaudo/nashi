// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_matchesComponents_week_fields(_ r: Recorder) {
    var cal = Calendar(identifier: .iso8601)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757252800)  // 2024-12-30T12:00:00Z
    r.record("matches", cal.date(date, matchesComponents: DateComponents(weekOfYear: 1, yearForWeekOfYear: 2025)))
}
