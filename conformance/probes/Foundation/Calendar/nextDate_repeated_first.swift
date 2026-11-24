// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_repeated_first(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 783705600)  // 2025-11-01T16:00:00Z
    let result = cal.nextDate(after: date, matching: DateComponents(hour: 1, minute: 30), matchingPolicy: .nextTime, repeatedTimePolicy: .first)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
