// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_hebrew_fields(_ r: Recorder) {
    var cal = Calendar(identifier: .hebrew)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 732196800)  // 2024-03-15T12:00:00Z
    let dc = cal.dateComponents([.era, .year, .month, .day, .isLeapMonth], from: date)
    r.record("era", dc.era)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
    r.record("isLeapMonth", dc.isLeapMonth)
}
