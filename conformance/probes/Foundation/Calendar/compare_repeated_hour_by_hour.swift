// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compare_repeated_hour_by_hour(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 783754200)  // 2025-11-02T05:30:00Z
    let second = Date(timeIntervalSinceReferenceDate: 783757800)  // 2025-11-02T06:30:00Z
    let order = cal.compare(first, to: second, toGranularity: .hour)
    var name = "same"
    if order == .orderedAscending { name = "ascending" }
    if order == .orderedDescending { name = "descending" }
    r.record("order", name)
}
