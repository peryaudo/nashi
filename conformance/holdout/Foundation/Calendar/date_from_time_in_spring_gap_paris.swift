// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_time_in_spring_gap_paris(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    cal.locale = Locale(identifier: "fr_FR")
    let result = cal.date(from: DateComponents(year: 2025, month: 3, day: 30, hour: 2, minute: 30))
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
