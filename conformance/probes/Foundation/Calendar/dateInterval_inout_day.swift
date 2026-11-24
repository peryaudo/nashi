// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateInterval_inout_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    var start = Date(timeIntervalSinceReferenceDate: -1)
    var interval: TimeInterval = -1
    let found = cal.dateInterval(of: .day, start: &start, interval: &interval, for: date)
    r.record("found", found)
    r.record("start", start.timeIntervalSinceReferenceDate)
    r.record("interval", interval)
}
