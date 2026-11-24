// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySettingHour_repeated_first_explicit(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 783795600)  // 2025-11-02T17:00:00Z
    let result = cal.date(bySettingHour: 1, minute: 30, second: 0, of: date, repeatedTimePolicy: .first)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
