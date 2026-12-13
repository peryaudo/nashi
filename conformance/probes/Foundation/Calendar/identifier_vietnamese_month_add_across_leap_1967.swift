// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_vietnamese_month_add_across_leap_1967(_ r: Recorder) {
    var cal = Calendar(identifier: .vietnamese)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: -1072872000)
    let s = cal.dateComponents([.year, .month, .day, .isLeapMonth], from: start)
    r.record("start", [s.year ?? -1, s.month ?? -1, s.day ?? -1, (s.isLeapMonth ?? false) ? 1 : 0])
    var years: [Int] = []
    var months: [Int] = []
    var days: [Int] = []
    var leaps: [Bool] = []
    for n in -14...14 {
        guard let d = cal.date(byAdding: .month, value: n, to: start) else {
            years.append(-1); months.append(-1); days.append(-1); leaps.append(false)
            continue
        }
        let dc = cal.dateComponents([.year, .month, .day, .isLeapMonth], from: d)
        years.append(dc.year ?? -1)
        months.append(dc.month ?? -1)
        days.append(dc.day ?? -1)
        leaps.append(dc.isLeapMonth ?? false)
    }
    r.record("years", years)
    r.record("months", months)
    r.record("days", days)
    r.record("leaps", leaps)
    let monthsInYear = cal.range(of: .month, in: .year, for: start)
    r.record("month_range_in_year", [monthsInYear?.lowerBound ?? -1, monthsInYear?.upperBound ?? -1])
    let daysInMonth = cal.range(of: .day, in: .month, for: start)
    r.record("day_range_in_month", [daysInMonth?.lowerBound ?? -1, daysInMonth?.upperBound ?? -1])
}
