// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_coupling_calendar_then_time_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var c = DateComponents()
    c.calendar = cal
    r.record("afterCalendar", c.calendar?.timeZone.identifier)
    c.timeZone = TimeZone(identifier: "America/New_York")!
    r.record("afterZoneCalendar", c.calendar?.timeZone.identifier)
    r.record("afterZoneZone", c.timeZone?.identifier)
    c.timeZone = nil
    r.record("afterNilCalendar", c.calendar?.timeZone.identifier)
    r.record("afterNilZone", c.timeZone?.identifier)
}
