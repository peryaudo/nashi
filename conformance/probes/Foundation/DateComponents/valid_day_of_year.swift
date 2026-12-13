// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_day_of_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var a = DateComponents(calendar: cal, year: 2023)
    a.dayOfYear = 366
    var b = DateComponents(calendar: cal, year: 2024)
    b.dayOfYear = 366
    var c = DateComponents(calendar: cal, year: 2023)
    c.dayOfYear = 365
    r.record("y2023d366", a.isValidDate)
    r.record("y2024d366", b.isValidDate)
    r.record("y2023d365", c.isValidDate)
}
