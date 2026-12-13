// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_date_calendar_zone_only(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var ny = cal
    ny.timeZone = TimeZone(identifier: "America/New_York")!
    let c = DateComponents(calendar: ny, year: 2024, month: 3, day: 9, hour: 12)
    r.record("interval", c.date?.timeIntervalSinceReferenceDate)
}
