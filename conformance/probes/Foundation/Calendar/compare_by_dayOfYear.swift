// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compare_by_dayOfYear(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 762483600)  // 2025-03-01T01:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 762562800)  // 2025-03-01T23:00:00Z
    let order = cal.compare(first, to: second, toGranularity: .dayOfYear)
    var name = "same"
    if order == .orderedAscending { name = "ascending" }
    if order == .orderedDescending { name = "descending" }
    r.record("order", name)
}
