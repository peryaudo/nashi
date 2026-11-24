// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_day_overflow_leap(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let result = cal.date(from: DateComponents(year: 2024, month: 2, day: 30))
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
