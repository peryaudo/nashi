// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_in_zone_overrides_calendar_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771645600)  // 2025-06-15T02:00:00Z
    let dc = cal.dateComponents(in: TimeZone(identifier: "America/New_York")!, from: date)
    r.record("day", dc.day)
    r.record("hour", dc.hour)
}
