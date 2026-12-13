// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_value_for_non_numeric_components(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let tz = TimeZone(identifier: "Asia/Tokyo")!
    var c = DateComponents(calendar: cal, timeZone: tz, year: 2024)
    c.isLeapMonth = true
    c.isRepeatedDay = true
    r.record("calendar", c.value(for: .calendar))
    r.record("timeZone", c.value(for: .timeZone))
    r.record("isLeapMonth", c.value(for: .isLeapMonth))
    r.record("isRepeatedDay", c.value(for: .isRepeatedDay))
}
