// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_weekdaySymbols_independent_of_firstWeekday(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_GB")
    cal.firstWeekday = 2
    r.record("first", cal.weekdaySymbols.first)
    r.record("count", cal.weekdaySymbols.count)
}
