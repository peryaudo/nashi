// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_date_other_calendar_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var tk = cal
    tk.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    let c = DateComponents(calendar: tk, year: 2000, month: 1, day: 1)
    r.record("interval", c.date?.timeIntervalSinceReferenceDate)
}
