// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_enumerateDates_nanosecond_requested(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771685200)  // 2025-06-15T13:00:00Z
    var dates: [Double?] = []
    var exact: [Bool] = []
    cal.enumerateDates(startingAfter: date, matching: DateComponents(nanosecond: 250_000_000), matchingPolicy: .nextTime) { found, exactMatch, stop in
        dates.append(found?.timeIntervalSinceReferenceDate)
        exact.append(exactMatch)
        if dates.count >= 3 { stop = true }
    }
    r.record("dates", dates)
    r.record("exact", exact)
}
