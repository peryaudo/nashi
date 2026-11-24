// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compare_same_era_by_era(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: -3187296000)  // 1900-01-01T00:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771638400)  // 2025-06-15T00:00:00Z
    let order = cal.compare(first, to: second, toGranularity: .era)
    var name = "same"
    if order == .orderedAscending { name = "ascending" }
    if order == .orderedDescending { name = "descending" }
    r.record("order", name)
}
