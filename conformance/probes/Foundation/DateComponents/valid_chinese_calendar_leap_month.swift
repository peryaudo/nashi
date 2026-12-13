// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_chinese_calendar_leap_month(_ r: Recorder) {
    var ch = Calendar(identifier: .chinese)
    ch.timeZone = TimeZone(identifier: "GMT")!
    ch.locale = Locale(identifier: "en_US_POSIX")
    var c = DateComponents(calendar: ch, year: 41, month: 6, day: 1)
    r.record("noFlag", c.isValidDate)
    c.isLeapMonth = false
    r.record("leapFalse", c.isValidDate)
    c.isLeapMonth = true
    r.record("leapTrue", c.isValidDate)
}
