// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySettingHour_gap_default_policy_paris(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    cal.locale = Locale(identifier: "fr_FR")
    let date = Date(timeIntervalSinceReferenceDate: 765021600)  // 2025-03-30T10:00:00Z
    let result = cal.date(bySettingHour: 2, minute: 30, second: 0, of: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
