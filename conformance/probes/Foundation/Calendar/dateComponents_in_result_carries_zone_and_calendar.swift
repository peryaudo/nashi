// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_in_result_carries_zone_and_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    let dc = cal.dateComponents(in: TimeZone(identifier: "Europe/Paris")!, from: date)
    r.record("hour", dc.hour)
    r.record("zone", dc.timeZone?.identifier)
    r.record("hasCalendar", dc.calendar != nil)
    r.record("calendarZone", dc.calendar?.timeZone.identifier)
}
