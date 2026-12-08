// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_vietnamese_versus_chinese_1985(_ r: Recorder) {
    for id: (Calendar.Identifier, String) in [(.vietnamese, "vietnamese"), (.chinese, "chinese")] {
        var cal = Calendar(identifier: id.0)
        cal.timeZone = TimeZone(identifier: "UTC")!
        cal.locale = Locale(identifier: "en_US")
        let dc = cal.dateComponents([.era, .year, .month, .day, .isLeapMonth], from: Date(timeIntervalSinceReferenceDate: -502200000))  // 1985-02-01T12:00:00Z
        r.record("\(id.1)_era", dc.era)
        r.record("\(id.1)_year", dc.year)
        r.record("\(id.1)_month", dc.month)
        r.record("\(id.1)_day", dc.day)
        r.record("\(id.1)_isLeapMonth", dc.isLeapMonth)
    }
}
