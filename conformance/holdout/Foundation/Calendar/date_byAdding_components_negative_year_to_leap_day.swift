// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_negative_year_to_leap_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 857131200)  // 2028-02-29T12:00:00Z
    let result = cal.date(byAdding: DateComponents(year: -4), to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
