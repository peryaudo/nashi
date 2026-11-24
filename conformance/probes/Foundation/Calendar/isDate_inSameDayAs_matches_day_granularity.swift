// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_inSameDayAs_matches_day_granularity(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771642000)  // 2025-06-15T01:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771728400)  // 2025-06-16T01:00:00Z
    r.record("same", cal.isDate(first, inSameDayAs: second) == cal.isDate(first, equalTo: second, toGranularity: .day))
}
