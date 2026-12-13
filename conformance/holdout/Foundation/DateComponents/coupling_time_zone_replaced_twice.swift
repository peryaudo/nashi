// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_coupling_time_zone_replaced_twice(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var c = DateComponents(calendar: cal)
    c.timeZone = TimeZone(identifier: "Europe/Paris")!
    c.timeZone = TimeZone(identifier: "Pacific/Auckland")!
    r.record("calendarZone", c.calendar?.timeZone.identifier)
    r.record("zone", c.timeZone?.identifier)
}
