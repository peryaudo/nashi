// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_before_common_era(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: -63145440000)  // about one year before 0001-01-01
    let dc = cal.dateComponents([.era, .year, .month, .day], from: date)
    r.record("era", dc.era)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
}
