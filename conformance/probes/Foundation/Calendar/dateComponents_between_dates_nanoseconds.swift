// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_nanoseconds(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 757382401.5)  // 2025-01-01T00:00:01Z
    let dc = cal.dateComponents([.second, .nanosecond], from: start, to: end)
    r.record("second", dc.second)
    r.record("nanosecond", dc.nanosecond)
}
