// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_maximumRange_gregorian_time_units(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let hour = cal.maximumRange(of: .hour)
    r.record("hourLower", hour?.lowerBound)
    r.record("hourUpper", hour?.upperBound)
    let minute = cal.maximumRange(of: .minute)
    r.record("minuteLower", minute?.lowerBound)
    r.record("minuteUpper", minute?.upperBound)
    let second = cal.maximumRange(of: .second)
    r.record("secondLower", second?.lowerBound)
    r.record("secondUpper", second?.upperBound)
    let nanosecond = cal.maximumRange(of: .nanosecond)
    r.record("nanosecondLower", nanosecond?.lowerBound)
    r.record("nanosecondUpper", nanosecond?.upperBound)
}
