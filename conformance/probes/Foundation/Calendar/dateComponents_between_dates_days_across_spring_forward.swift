// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_dates_days_across_spring_forward(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 763146000)  // 2025-03-08T17:00:00Z
    let end = Date(timeIntervalSinceReferenceDate: 763228800)  // 2025-03-09T16:00:00Z
    let dc = cal.dateComponents([.day, .hour], from: start, to: end)
    r.record("day", dc.day)
    r.record("hour", dc.hour)
}
