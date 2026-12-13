// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_copy_keeps_calendar_and_flags(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.calendar = cal
    n.isLeapMonth = true
    n.nanosecond = 5
    let c = n.copy() as! NSDateComponents
    r.record("calendar", c.calendar?.identifier == .gregorian)
    r.record("leap", c.isLeapMonth)
    r.record("nanosecond", c.nanosecond)
}
