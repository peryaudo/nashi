// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_vietnamese_components_2026(_ r: Recorder) {
    for (k, id) in [("vietnamese", Calendar.Identifier.vietnamese), ("chinese", .chinese)] {
        var cal = Calendar(identifier: id)
        cal.timeZone = TimeZone(identifier: "UTC")!
        cal.locale = Locale(identifier: "en_US")
        let dc = cal.dateComponents([.era, .year, .month, .day, .isLeapMonth], from: Date(timeIntervalSinceReferenceDate: 788961600 + 200 * 86400))  // 2026-07-20T12:00:00Z
        r.record("\(k)_era", dc.era)
        r.record("\(k)_year", dc.year)
        r.record("\(k)_month", dc.month)
        r.record("\(k)_day", dc.day)
        r.record("\(k)_isLeapMonth", dc.isLeapMonth)
    }
}
