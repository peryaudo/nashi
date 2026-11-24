// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_same_year_by_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 788832000)  // 2025-12-31T00:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .year))
}
