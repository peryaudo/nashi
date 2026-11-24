// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateInterval_inout_day_spring_forward(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763228800)  // 2025-03-09T16:00:00Z
    var start = Date(timeIntervalSinceReferenceDate: -1)
    var interval: TimeInterval = -1
    let found = cal.dateInterval(of: .day, start: &start, interval: &interval, for: date)
    r.record("found", found)
    r.record("start", start.timeIntervalSinceReferenceDate)
    r.record("interval", interval)
}
