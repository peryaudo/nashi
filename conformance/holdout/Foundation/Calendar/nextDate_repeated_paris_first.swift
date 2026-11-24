// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_repeated_paris_first(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    cal.locale = Locale(identifier: "fr_FR")
    let date = Date(timeIntervalSinceReferenceDate: 783079200)  // 2025-10-25T10:00:00Z
    let result = cal.nextDate(after: date, matching: DateComponents(hour: 2, minute: 30), matchingPolicy: .nextTime, repeatedTimePolicy: .first)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
