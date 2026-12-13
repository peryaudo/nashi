// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_leap_month_in_gregorian(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var c = DateComponents(calendar: cal, year: 2024, month: 3, day: 9)
    c.isLeapMonth = true
    r.record("leapTrue", c.isValidDate)
    c.isLeapMonth = false
    r.record("leapFalse", c.isValidDate)
}
