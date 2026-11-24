// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_enumerateDates_february_29_next_time_exact_flags(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    var dates: [Double?] = []
    var exact: [Bool] = []
    cal.enumerateDates(startingAfter: date, matching: DateComponents(month: 2, day: 29), matchingPolicy: .nextTime) { found, exactMatch, stop in
        dates.append(found?.timeIntervalSinceReferenceDate)
        exact.append(exactMatch)
        if dates.count >= 4 { stop = true }
    }
    r.record("dates", dates)
    r.record("exact", exact)
}
