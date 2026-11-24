// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_maximumRange_gregorian_week_units(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let weekOfYear = cal.maximumRange(of: .weekOfYear)
    r.record("weekOfYearLower", weekOfYear?.lowerBound)
    r.record("weekOfYearUpper", weekOfYear?.upperBound)
    let weekOfMonth = cal.maximumRange(of: .weekOfMonth)
    r.record("weekOfMonthLower", weekOfMonth?.lowerBound)
    r.record("weekOfMonthUpper", weekOfMonth?.upperBound)
    let weekdayOrdinal = cal.maximumRange(of: .weekdayOrdinal)
    r.record("weekdayOrdinalLower", weekdayOrdinal?.lowerBound)
    r.record("weekdayOrdinalUpper", weekdayOrdinal?.upperBound)
    let yearForWeekOfYear = cal.maximumRange(of: .yearForWeekOfYear)
    r.record("yearForWeekOfYearLower", yearForWeekOfYear?.lowerBound)
    r.record("yearForWeekOfYearUpper", yearForWeekOfYear?.upperBound)
}
