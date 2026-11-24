// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateInterval_isLeapMonth_unit(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 768657600)  // 2025-05-11T12:00:00Z
    let interval = cal.dateInterval(of: .isLeapMonth, for: date)
    r.record("start", interval?.start.timeIntervalSinceReferenceDate)
    r.record("duration", interval?.duration)
}
