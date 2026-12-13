// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_calendar_presence(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let a = DateComponents(year: 2024)
    let b = DateComponents(calendar: cal, year: 2024)
    r.record("withVsWithout", a == b)
    r.record("sameCalendar", b == DateComponents(calendar: cal, year: 2024))
}
