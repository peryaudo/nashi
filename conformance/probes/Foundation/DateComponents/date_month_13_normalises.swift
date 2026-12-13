// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_date_month_13_normalises(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let c = DateComponents(calendar: cal, year: 2023, month: 13, day: 1)
    r.record("interval", c.date?.timeIntervalSinceReferenceDate)
}
