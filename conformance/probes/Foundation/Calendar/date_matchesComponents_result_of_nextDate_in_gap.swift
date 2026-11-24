// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_matchesComponents_result_of_nextDate_in_gap(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763146000)  // 2025-03-08T17:00:00Z
    let wanted = DateComponents(hour: 2, minute: 30)
    let found = cal.nextDate(after: date, matching: wanted, matchingPolicy: .nextTime)
    var matches: Bool? = nil
    if let found {
        matches = cal.date(found, matchesComponents: wanted)
    }
    r.record("matches", matches)
}
