// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_weekday_ordinal_negative(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 772113600)  // 2025-06-20T12:00:00Z
    let result = cal.date(byAdding: DateComponents(weekdayOrdinal: -2), to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
