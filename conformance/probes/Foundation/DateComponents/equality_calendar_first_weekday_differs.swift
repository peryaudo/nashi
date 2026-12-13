// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_calendar_first_weekday_differs(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var other = cal
    other.firstWeekday = 2
    r.record("firstWeekdayDiffers", DateComponents(calendar: cal, year: 1) == DateComponents(calendar: other, year: 1))
}
