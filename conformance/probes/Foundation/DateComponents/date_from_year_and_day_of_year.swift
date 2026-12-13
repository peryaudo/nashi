// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_date_from_year_and_day_of_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var c = DateComponents()
    c.calendar = cal
    c.year = 2023
    c.dayOfYear = 200
    r.record("interval", c.date?.timeIntervalSinceReferenceDate)
}
