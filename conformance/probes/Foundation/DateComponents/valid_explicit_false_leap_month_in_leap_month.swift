// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_explicit_false_leap_month_in_leap_month(_ r: Recorder) {
    var ch = Calendar(identifier: .chinese)
    ch.timeZone = TimeZone(identifier: "GMT")!
    ch.locale = Locale(identifier: "en_US_POSIX")
    let d = Date(timeIntervalSince1970: 1679745600)
    var c = ch.dateComponents([.era, .year, .month, .day, .isLeapMonth], from: d)
    c.calendar = ch
    r.record("derivedLeap", c.isLeapMonth)
    r.record("month", c.month)
    r.record("derivedValid", c.isValidDate)
    c.isLeapMonth = false
    r.record("falseValid", c.isValidDate)
    c.isLeapMonth = nil
    r.record("nilValid", c.isValidDate)
    c.isLeapMonth = true
    r.record("trueValid", c.isValidDate)
    r.record("falseInCalendar", { var e = c; e.isLeapMonth = false; return e.isValidDate(in: ch) }())
}
