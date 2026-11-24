// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compare_by_yearForWeekOfYear(_ r: Recorder) {
    var cal = Calendar(identifier: .iso8601)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 757252800)  // 2024-12-30T12:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 770990400)  // 2025-06-07T12:00:00Z
    let order = cal.compare(first, to: second, toGranularity: .yearForWeekOfYear)
    var name = "same"
    if order == .orderedAscending { name = "ascending" }
    if order == .orderedDescending { name = "descending" }
    r.record("order", name)
}
