// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_enumerateDates_minute_27_backward(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    var dates: [Double?] = []
    var exact: [Bool] = []
    cal.enumerateDates(startingAfter: date, matching: DateComponents(minute: 27), matchingPolicy: .nextTime, direction: .backward) { found, exactMatch, stop in
        dates.append(found?.timeIntervalSinceReferenceDate)
        exact.append(exactMatch)
        if dates.count >= 3 { stop = true }
    }
    r.record("dates", dates)
    r.record("exact", exact)
}
