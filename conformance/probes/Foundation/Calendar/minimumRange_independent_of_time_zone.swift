// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_minimumRange_independent_of_time_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let hour = cal.minimumRange(of: .hour)
    r.record("hourLower", hour?.lowerBound)
    r.record("hourUpper", hour?.upperBound)
    let day = cal.minimumRange(of: .day)
    r.record("dayLower", day?.lowerBound)
    r.record("dayUpper", day?.upperBound)
}
