// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_gap_backward_nextTime_paris(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    cal.locale = Locale(identifier: "fr_FR")
    let date = Date(timeIntervalSinceReferenceDate: 765028800)  // 2025-03-30T12:00:00Z
    let result = cal.nextDate(after: date, matching: DateComponents(hour: 2, minute: 30), matchingPolicy: .nextTime, direction: .backward)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
