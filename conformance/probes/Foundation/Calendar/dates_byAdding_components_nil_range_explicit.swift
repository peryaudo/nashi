// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byAdding_components_nil_range_explicit(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771685200)  // 2025-06-15T13:00:00Z
    let sequence = cal.dates(byAdding: DateComponents(hour: 12), startingAt: date, in: nil, wrappingComponents: false)
    var times: [Double] = []
    for found in sequence.prefix(3) {
        times.append(found.timeIntervalSinceReferenceDate)
    }
    r.record("dates", times)
}
