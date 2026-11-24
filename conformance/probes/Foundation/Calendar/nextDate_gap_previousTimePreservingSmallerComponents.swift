// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_gap_previousTimePreservingSmallerComponents(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763146000)  // 2025-03-08T17:00:00Z
    let result = cal.nextDate(after: date, matching: DateComponents(hour: 2, minute: 30), matchingPolicy: .previousTimePreservingSmallerComponents)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
