// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_date_year_and_dayofyear(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let c = DateComponents(calendar: cal, year: 2024)
    var d = c
    d.dayOfYear = 60
    r.record("interval", d.date?.timeIntervalSinceReferenceDate)
}
