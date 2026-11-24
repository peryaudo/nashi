// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_components_day_across_spring_forward(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763146000)  // 2025-03-08T17:00:00Z
    let result = cal.date(byAdding: DateComponents(day: 1), to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
