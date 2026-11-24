// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byAdding_value_year_from_leap_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 730900800)  // 2024-02-29T12:00:00Z
    let sequence = cal.dates(byAdding: .year, value: 1, startingAt: date)
    var times: [Double] = []
    for found in sequence.prefix(5) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
