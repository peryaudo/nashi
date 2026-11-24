// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_subsecond_by_nanosecond(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771681600.25)  // 2025-06-15T12:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771681600.75)  // 2025-06-15T12:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .nanosecond))
}
