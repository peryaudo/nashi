// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_maximumRange_gregorian_era_quarter_day_of_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let era = cal.maximumRange(of: .era)
    r.record("eraLower", era?.lowerBound)
    r.record("eraUpper", era?.upperBound)
    let quarter = cal.maximumRange(of: .quarter)
    r.record("quarterLower", quarter?.lowerBound)
    r.record("quarterUpper", quarter?.upperBound)
    let dayOfYear = cal.maximumRange(of: .dayOfYear)
    r.record("dayOfYearLower", dayOfYear?.lowerBound)
    r.record("dayOfYearUpper", dayOfYear?.upperBound)
}
