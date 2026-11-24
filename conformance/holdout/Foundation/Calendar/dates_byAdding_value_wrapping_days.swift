// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byAdding_value_wrapping_days(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 760449600)  // 2025-02-05T12:00:00Z
    let sequence = cal.dates(byAdding: .day, value: 10, startingAt: date, wrappingComponents: true)
    var times: [Double] = []
    for found in sequence.prefix(4) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
