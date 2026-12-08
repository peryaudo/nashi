// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_malayalam_ranges_by_month_2026(_ r: Recorder) {
    var cal = Calendar(identifier: .malayalam)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var mUpper: [Int] = []
    var dLower: [Int] = []
    var dUpper: [Int] = []
    let starts: [Double] = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334]
    for s in starts {
        let date = Date(timeIntervalSinceReferenceDate: 788961600 + s * 86400)  // noon of the first of each Gregorian month of 2026
        mUpper.append(cal.range(of: .month, in: .year, for: date)?.upperBound ?? -1)
        let d = cal.range(of: .day, in: .month, for: date)
        dLower.append(d?.lowerBound ?? -1)
        dUpper.append(d?.upperBound ?? -1)
    }
    r.record("monthsUpper", mUpper)
    r.record("daysLower", dLower)
    r.record("daysUpper", dUpper)
}
