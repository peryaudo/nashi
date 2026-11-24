// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_ordinality_nanosecond_in_second(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771296400.25)  // 2025-06-11T01:00:00Z
    r.record("ordinal", cal.ordinality(of: .nanosecond, in: .second, for: date))
}
