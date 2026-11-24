// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compare_same_week_by_weekOfYear_monday_first(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.firstWeekday = 2
    let first = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 772200000)  // 2025-06-21T12:00:00Z
    let order = cal.compare(first, to: second, toGranularity: .weekOfYear)
    var name = "same"
    if order == .orderedAscending { name = "ascending" }
    if order == .orderedDescending { name = "descending" }
    r.record("order", name)
}
