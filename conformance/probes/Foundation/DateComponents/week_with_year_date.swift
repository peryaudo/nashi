// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_week_with_year_date(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.calendar = cal
    n.year = 2024
    n.weekOfYear = 10
    r.record("interval", n.date?.timeIntervalSinceReferenceDate)
}
