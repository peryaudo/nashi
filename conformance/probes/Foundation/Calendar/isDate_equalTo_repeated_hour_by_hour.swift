// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_repeated_hour_by_hour(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 783754200)  // 2025-11-02T05:30:00Z
    let second = Date(timeIntervalSinceReferenceDate: 783757800)  // 2025-11-02T06:30:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .hour))
}
