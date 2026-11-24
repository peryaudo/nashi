// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_ordinality_month_in_day_is_invalid(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771336000)  // 2025-06-11T12:00:00Z
    r.record("ordinal", cal.ordinality(of: .month, in: .day, for: date))
}
