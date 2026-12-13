// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_in_other_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let c = DateComponents(year: 2024, month: 2, day: 29)
    r.record("inGregorian", c.isValidDate(in: cal))
    let iso = Calendar(identifier: .iso8601)
    r.record("inISO", c.isValidDate(in: iso))
    let withCalendar = DateComponents(calendar: cal, year: 2023, month: 2, day: 29)
    r.record("argumentOverrides", withCalendar.isValidDate(in: cal))
}
