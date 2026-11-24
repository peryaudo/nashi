// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_weekday_ordinal(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let result = cal.date(from: DateComponents(year: 2025, month: 6, weekday: 3, weekdayOrdinal: 2))
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
