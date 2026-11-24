// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_maximumRange_iso8601_week_units(_ r: Recorder) {
    var cal = Calendar(identifier: .iso8601)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let weekOfYear = cal.maximumRange(of: .weekOfYear)
    r.record("weekOfYearLower", weekOfYear?.lowerBound)
    r.record("weekOfYearUpper", weekOfYear?.upperBound)
    let weekOfMonth = cal.maximumRange(of: .weekOfMonth)
    r.record("weekOfMonthLower", weekOfMonth?.lowerBound)
    r.record("weekOfMonthUpper", weekOfMonth?.upperBound)
    let weekday = cal.maximumRange(of: .weekday)
    r.record("weekdayLower", weekday?.lowerBound)
    r.record("weekdayUpper", weekday?.upperBound)
}
