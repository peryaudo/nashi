// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_backward_start_already_matches(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771670800)  // 2025-06-15T09:00:00Z
    let result = cal.nextDate(after: date, matching: DateComponents(hour: 9), matchingPolicy: .nextTime, direction: .backward)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
