// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_day_30_from_february_next_time(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 760060800)  // 2025-02-01T00:00:00Z
    let result = cal.nextDate(after: date, matching: DateComponents(day: 30), matchingPolicy: .nextTime)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
