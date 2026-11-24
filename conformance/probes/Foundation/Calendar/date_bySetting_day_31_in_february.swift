// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySetting_day_31_in_february(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 760881600)  // 2025-02-10T12:00:00Z
    let result = cal.date(bySetting: .day, value: 31, of: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
