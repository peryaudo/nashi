// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_value_nanoseconds_fraction(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 772545600.5)  // 2025-06-25T12:00:00Z
    let result = cal.date(byAdding: .nanosecond, value: 250000000, to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
