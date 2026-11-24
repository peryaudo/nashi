// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_backward_minute_has_zero_seconds(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let result = cal.nextDate(after: date, matching: DateComponents(minute: 27), matchingPolicy: .nextTime, direction: .backward)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
