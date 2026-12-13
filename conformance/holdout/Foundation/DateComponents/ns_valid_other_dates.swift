// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_valid_other_dates(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.year = 2100; n.month = 2; n.day = 29
    r.record("noCalendar", n.isValidDate)
    r.record("feb29", n.isValidDate(in: cal))
    n.month = 4; n.day = 30
    n.calendar = cal
    r.record("apr30", n.isValidDate)
    n.minute = 75
    r.record("minute75", n.isValidDate)
}
