// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_firstWeekday_set_out_of_range(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.firstWeekday = 8
    let high = cal.firstWeekday
    cal.firstWeekday = 0
    r.record("afterEight", high)
    r.record("afterZero", cal.firstWeekday)
}
