// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_malayalam_ranges_by_month_2025(_ r: Recorder) {
    var cal = Calendar(identifier: .malayalam)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var mLower: [Int] = []
    var mUpper: [Int] = []
    var dLower: [Int] = []
    var dUpper: [Int] = []
    let starts: [Double] = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334]
    for s in starts {
        let date = Date(timeIntervalSinceReferenceDate: 757425600 + s * 86400)  // noon of the first of each Gregorian month of 2025
        let m = cal.range(of: .month, in: .year, for: date)
        let d = cal.range(of: .day, in: .month, for: date)
        mLower.append(m?.lowerBound ?? -1)
        mUpper.append(m?.upperBound ?? -1)
        dLower.append(d?.lowerBound ?? -1)
        dUpper.append(d?.upperBound ?? -1)
    }
    r.record("monthsLower", mLower)
    r.record("monthsUpper", mUpper)
    r.record("daysLower", dLower)
    r.record("daysUpper", dUpper)
}
