// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compare_later_first_by_hour(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771721200)  // 2025-06-15T23:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771642000)  // 2025-06-15T01:00:00Z
    let order = cal.compare(first, to: second, toGranularity: .hour)
    var name = "same"
    if order == .orderedAscending { name = "ascending" }
    if order == .orderedDescending { name = "descending" }
    r.record("order", name)
}
