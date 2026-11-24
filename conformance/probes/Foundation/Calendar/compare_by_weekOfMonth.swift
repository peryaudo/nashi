// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compare_by_weekOfMonth(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 770472000)  // 2025-06-01T12:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 770990400)  // 2025-06-07T12:00:00Z
    let order = cal.compare(first, to: second, toGranularity: .weekOfMonth)
    var name = "same"
    if order == .orderedAscending { name = "ascending" }
    if order == .orderedDescending { name = "descending" }
    r.record("order", name)
}
