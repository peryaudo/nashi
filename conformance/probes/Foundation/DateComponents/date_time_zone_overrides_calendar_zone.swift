// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_date_time_zone_overrides_calendar_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var ny = cal
    ny.timeZone = TimeZone(identifier: "America/New_York")!
    let c = DateComponents(calendar: ny, timeZone: TimeZone(identifier: "GMT")!, year: 2024, month: 3, day: 9, hour: 12)
    r.record("interval", c.date?.timeIntervalSinceReferenceDate)
    r.record("calendarZoneAfter", c.calendar?.timeZone.identifier)
}
