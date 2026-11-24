// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_day_of_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771685200)  // 2025-06-15T13:00:00Z
    var dc = DateComponents()
    dc.dayOfYear = 60
    let result = cal.nextDate(after: date, matching: dc, matchingPolicy: .nextTime)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
