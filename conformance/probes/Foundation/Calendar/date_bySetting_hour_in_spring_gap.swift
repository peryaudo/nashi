// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySetting_hour_in_spring_gap(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763191000)  // 2025-03-09T05:30:00Z
    let result = cal.date(bySetting: .hour, value: 2, of: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
