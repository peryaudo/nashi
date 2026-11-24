// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_maximumRange_islamic_civil(_ r: Recorder) {
    var cal = Calendar(identifier: .islamicCivil)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let month = cal.maximumRange(of: .month)
    r.record("monthLower", month?.lowerBound)
    r.record("monthUpper", month?.upperBound)
    let day = cal.maximumRange(of: .day)
    r.record("dayLower", day?.lowerBound)
    r.record("dayUpper", day?.upperBound)
    let dayOfYear = cal.maximumRange(of: .dayOfYear)
    r.record("dayOfYearLower", dayOfYear?.lowerBound)
    r.record("dayOfYearUpper", dayOfYear?.upperBound)
}
