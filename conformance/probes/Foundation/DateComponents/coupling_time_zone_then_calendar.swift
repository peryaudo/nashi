// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_coupling_time_zone_then_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var c = DateComponents()
    c.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    c.calendar = cal
    r.record("calendarZone", c.calendar?.timeZone.identifier)
    r.record("zone", c.timeZone?.identifier)
    r.record("localCalendarZone", cal.timeZone.identifier)
}
