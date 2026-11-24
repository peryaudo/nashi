// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySettingHour_gap_previous_preserving(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763228800)  // 2025-03-09T16:00:00Z
    let result = cal.date(bySettingHour: 2, minute: 30, second: 0, of: date, matchingPolicy: .previousTimePreservingSmallerComponents)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
