// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_maximumRange_gregorian_date_units(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let year = cal.maximumRange(of: .year)
    r.record("yearLower", year?.lowerBound)
    r.record("yearUpper", year?.upperBound)
    let month = cal.maximumRange(of: .month)
    r.record("monthLower", month?.lowerBound)
    r.record("monthUpper", month?.upperBound)
    let day = cal.maximumRange(of: .day)
    r.record("dayLower", day?.lowerBound)
    r.record("dayUpper", day?.upperBound)
    let weekday = cal.maximumRange(of: .weekday)
    r.record("weekdayLower", weekday?.lowerBound)
    r.record("weekdayUpper", weekday?.upperBound)
}
