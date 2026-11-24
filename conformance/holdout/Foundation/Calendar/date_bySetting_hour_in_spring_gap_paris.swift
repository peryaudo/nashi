// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySetting_hour_in_spring_gap_paris(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    cal.locale = Locale(identifier: "fr_FR")
    let date = Date(timeIntervalSinceReferenceDate: 764983800)  // 2025-03-29T23:30:00Z
    let result = cal.date(bySetting: .hour, value: 2, of: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
