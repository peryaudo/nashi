// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySettingHour_noon_new_york(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757393200)  // 2025-01-01T03:00:00Z
    let result = cal.date(bySettingHour: 12, minute: 0, second: 0, of: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
