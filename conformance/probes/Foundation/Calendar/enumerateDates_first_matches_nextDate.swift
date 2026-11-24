// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_enumerateDates_first_matches_nextDate(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763146000)  // 2025-03-08T17:00:00Z
    var first: Date? = nil
    cal.enumerateDates(startingAfter: date, matching: DateComponents(hour: 2, minute: 30), matchingPolicy: .nextTimePreservingSmallerComponents) { found, _, stop in
        first = found
        stop = true
    }
    let next = cal.nextDate(after: date, matching: DateComponents(hour: 2, minute: 30), matchingPolicy: .nextTimePreservingSmallerComponents)
    r.record("same", first == next)
}
