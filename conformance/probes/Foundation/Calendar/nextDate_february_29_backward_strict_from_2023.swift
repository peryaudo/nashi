// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_february_29_backward_strict_from_2023(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 694224000)  // 2023-01-01T00:00:00Z
    let result = cal.nextDate(after: date, matching: DateComponents(month: 2, day: 29), matchingPolicy: .strict, direction: .backward)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
