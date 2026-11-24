// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_repeated_hour_first(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 783754200)  // 2025-11-02T05:30:00Z
    let dc = cal.dateComponents([.hour, .minute], from: date)
    r.record("hour", dc.hour)
    r.record("minute", dc.minute)
}
