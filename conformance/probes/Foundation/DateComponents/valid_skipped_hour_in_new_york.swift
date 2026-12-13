// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_skipped_hour_in_new_york(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var ny = cal
    ny.timeZone = TimeZone(identifier: "America/New_York")!
    let c = DateComponents(calendar: ny, year: 2024, month: 3, day: 10, hour: 2, minute: 30)
    r.record("calendarZone", c.isValidDate)
    let g = DateComponents(calendar: ny, timeZone: TimeZone(identifier: "GMT")!, year: 2024, month: 3, day: 10, hour: 2, minute: 30)
    r.record("timeZoneGMT", g.isValidDate)
}
