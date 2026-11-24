// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_nanosecond_half(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930.5)  // 2025-06-15T13:45:30Z
    let dc = cal.dateComponents([.second, .nanosecond], from: date)
    r.record("second", dc.second)
    r.record("nanosecond", dc.nanosecond)
}
