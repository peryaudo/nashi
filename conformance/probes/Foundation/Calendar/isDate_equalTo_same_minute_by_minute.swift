// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_same_minute_by_minute(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771683401)  // 2025-06-15T12:30:01Z
    let second = Date(timeIntervalSinceReferenceDate: 771683459)  // 2025-06-15T12:30:59Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .minute))
}
