// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_same_quarter_by_quarter(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 765158400)  // 2025-04-01T00:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 772934400)  // 2025-06-30T00:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .quarter))
}
