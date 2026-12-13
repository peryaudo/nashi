// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_date_day_0_and_hour_25(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let a = DateComponents(calendar: cal, year: 2024, month: 3, day: 0)
    r.record("day0", a.date?.timeIntervalSinceReferenceDate)
    let b = DateComponents(calendar: cal, year: 2024, month: 3, day: 1, hour: 25)
    r.record("hour25", b.date?.timeIntervalSinceReferenceDate)
}
