// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_set_value_for_non_numeric_components(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let tz = TimeZone(identifier: "Asia/Tokyo")!
    var c = DateComponents(calendar: cal, timeZone: tz, year: 2024)
    c.isLeapMonth = false
    let before = c
    c.setValue(5, for: .calendar)
    c.setValue(5, for: .timeZone)
    c.setValue(1, for: .isLeapMonth)
    c.setValue(1, for: .isRepeatedDay)
    r.record("unchanged", c == before)
    r.record("leap", c.isLeapMonth)
    r.record("repeated", c.isRepeatedDay)
    r.record("year", c.year)
}
