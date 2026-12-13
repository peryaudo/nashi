// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_date_other_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.year = 1998; n.month = 7; n.day = 4; n.hour = 6
    r.record("noCalendar", n.date == nil)
    n.calendar = cal
    r.record("interval", n.date?.timeIntervalSinceReferenceDate)
    n.timeZone = TimeZone(identifier: "America/Chicago")!
    r.record("overridden", n.date?.timeIntervalSinceReferenceDate)
}
