// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_day_31_next_time(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 765158400)  // 2025-04-01T00:00:00Z
    let result = cal.nextDate(after: date, matching: DateComponents(day: 31), matchingPolicy: .nextTime)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
