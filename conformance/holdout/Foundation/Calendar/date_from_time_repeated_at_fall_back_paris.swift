// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_time_repeated_at_fall_back_paris(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    cal.locale = Locale(identifier: "fr_FR")
    let result = cal.date(from: DateComponents(year: 2025, month: 10, day: 26, hour: 2, minute: 30))
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
