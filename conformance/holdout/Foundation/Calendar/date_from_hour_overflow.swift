// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_hour_overflow(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let result = cal.date(from: DateComponents(year: 2025, month: 12, day: 31, hour: 30))
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
