// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compare_same_weekday_other_week_by_weekday(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771076800)  // 2025-06-08T12:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    let order = cal.compare(first, to: second, toGranularity: .weekday)
    var name = "same"
    if order == .orderedAscending { name = "ascending" }
    if order == .orderedDescending { name = "descending" }
    r.record("order", name)
}
