// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_by_dayOfYear(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 762483600)  // 2025-03-01T01:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 762562800)  // 2025-03-01T23:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .dayOfYear))
}
