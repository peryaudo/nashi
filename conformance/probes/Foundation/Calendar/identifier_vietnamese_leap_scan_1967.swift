// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_vietnamese_leap_scan_1967(_ r: Recorder) {
    var cal = Calendar(identifier: .vietnamese)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var years: [Int] = []
    var months: [Int] = []
    var days: [Int] = []
    var leaps: [Bool] = []
    var back: [Double] = []
    for i in 0..<400 {
        let date = Date(timeIntervalSinceReferenceDate: -1072872000 + Double(i) * 86400)
        let dc = cal.dateComponents([.year, .month, .day, .isLeapMonth], from: date)
        years.append(dc.year ?? -1)
        months.append(dc.month ?? -1)
        days.append(dc.day ?? -1)
        leaps.append(dc.isLeapMonth ?? false)
        var rt = DateComponents()
        rt.year = dc.year
        rt.month = dc.month
        rt.day = dc.day
        rt.isLeapMonth = dc.isLeapMonth
        rt.hour = 12
        let d2 = cal.date(from: rt)
        back.append(d2.map { ($0.timeIntervalSince(date)) / 86400 } ?? -999)
    }
    r.record("years", years)
    r.record("months", months)
    r.record("days", days)
    r.record("leaps", leaps)
    r.record("round_trip_day_offsets", back)
}
