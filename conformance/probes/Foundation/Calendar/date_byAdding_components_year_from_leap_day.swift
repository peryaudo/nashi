// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_year_from_leap_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 730900800)  // 2024-02-29T12:00:00Z
    let result = cal.date(byAdding: DateComponents(year: 1), to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
