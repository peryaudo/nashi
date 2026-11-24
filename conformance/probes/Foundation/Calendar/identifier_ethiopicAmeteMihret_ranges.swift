// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_ethiopicAmeteMihret_ranges(_ r: Recorder) {
    var cal = Calendar(identifier: .ethiopicAmeteMihret)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    let months = cal.range(of: .month, in: .year, for: date)
    let days = cal.range(of: .day, in: .month, for: date)
    r.record("monthsLower", months?.lowerBound)
    r.record("monthsUpper", months?.upperBound)
    r.record("daysLower", days?.lowerBound)
    r.record("daysUpper", days?.upperBound)
}
