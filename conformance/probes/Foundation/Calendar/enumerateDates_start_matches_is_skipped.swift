// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_enumerateDates_start_matches_is_skipped(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771724800)  // 2025-06-16T00:00:00Z
    var dates: [Double?] = []
    var exact: [Bool] = []
    cal.enumerateDates(startingAfter: date, matching: DateComponents(weekday: 2), matchingPolicy: .nextTime) { found, exactMatch, stop in
        dates.append(found?.timeIntervalSinceReferenceDate)
        exact.append(exactMatch)
        if dates.count >= 2 { stop = true }
    }
    r.record("dates", dates)
    r.record("exact", exact)
}
