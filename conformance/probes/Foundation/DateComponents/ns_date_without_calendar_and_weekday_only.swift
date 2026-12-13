// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_date_without_calendar_and_weekday_only(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.year = 2024; n.month = 3; n.day = 9
    r.record("noCalendar", n.date == nil)
    let w = NSDateComponents()
    w.calendar = cal
    w.weekday = 3
    r.record("weekdayOnly", w.date?.timeIntervalSinceReferenceDate)
}
