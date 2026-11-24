// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_enumerateDates_daily_across_gap_previous_preserving(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763059600)  // 2025-03-07T17:00:00Z
    var dates: [Double?] = []
    var exact: [Bool] = []
    cal.enumerateDates(startingAfter: date, matching: DateComponents(hour: 2, minute: 30), matchingPolicy: .previousTimePreservingSmallerComponents) { found, exactMatch, stop in
        dates.append(found?.timeIntervalSinceReferenceDate)
        exact.append(exactMatch)
        if dates.count >= 3 { stop = true }
    }
    r.record("dates", dates)
    r.record("exact", exact)
}
