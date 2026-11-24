// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byAdding_value_value_two_months(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 778334400)  // 2025-08-31T12:00:00Z
    let sequence = cal.dates(byAdding: .month, value: 2, startingAt: date)
    var times: [Double] = []
    for found in sequence.prefix(3) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
