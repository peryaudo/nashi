// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_malayalam_year_2026_components(_ r: Recorder) {
    var cal = Calendar(identifier: .malayalam)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var years: [Int] = []
    var months: [Int] = []
    var days: [Int] = []
    for i in 0..<365 {
        let date = Date(timeIntervalSinceReferenceDate: 788961600 + Double(i) * 86400)  // 2026-01-01T12:00:00Z + i days
        let dc = cal.dateComponents([.year, .month, .day], from: date)
        years.append(dc.year ?? -1)
        months.append(dc.month ?? -1)
        days.append(dc.day ?? -1)
    }
    r.record("years", years)
    r.record("months", months)
    r.record("days", days)
}
