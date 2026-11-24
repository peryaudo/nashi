// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_matchesComponents_day_of_year_leap(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 730990800)  // 2024-03-01T13:00:00Z
    var dc = DateComponents()
    dc.dayOfYear = 60
    r.record("matches", cal.date(date, matchesComponents: dc))
}
