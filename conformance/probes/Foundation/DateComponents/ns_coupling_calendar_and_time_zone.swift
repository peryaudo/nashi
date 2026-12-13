// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_coupling_calendar_and_time_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.calendar = cal
    r.record("afterCalendar", n.calendar?.timeZone.identifier)
    n.timeZone = TimeZone(identifier: "America/New_York")!
    r.record("afterZoneCalendar", n.calendar?.timeZone.identifier)
    r.record("afterZoneZone", n.timeZone?.identifier)
    n.timeZone = nil
    r.record("afterNilCalendar", n.calendar?.timeZone.identifier)
    r.record("afterNilZone", n.timeZone?.identifier)
    let m = NSDateComponents()
    m.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    m.calendar = cal
    r.record("orderCalendar", m.calendar?.timeZone.identifier)
    r.record("orderZone", m.timeZone?.identifier)
}
