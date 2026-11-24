// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySettingHour_drops_fraction(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930.5)  // 2025-06-15T13:45:30Z
    let result = cal.date(bySettingHour: 13, minute: 45, second: 30, of: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
