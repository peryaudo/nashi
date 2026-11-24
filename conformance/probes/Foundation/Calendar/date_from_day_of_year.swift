// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_day_of_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var dc = DateComponents(year: 2025)
    dc.dayOfYear = 100
    let result = cal.date(from: dc)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
