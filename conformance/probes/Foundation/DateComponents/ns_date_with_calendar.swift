// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_date_with_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.calendar = cal
    n.year = 2024; n.month = 3; n.day = 9; n.hour = 12
    r.record("interval", n.date?.timeIntervalSinceReferenceDate)
    n.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("intervalTokyo", n.date?.timeIntervalSinceReferenceDate)
}
