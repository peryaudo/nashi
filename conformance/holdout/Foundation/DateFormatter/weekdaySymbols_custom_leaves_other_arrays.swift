// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_weekdaySymbols_custom_leaves_other_arrays(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    let short = f.shortWeekdaySymbols
    let standalone = f.standaloneWeekdaySymbols
    f.weekdaySymbols = ["DayA", "DayB", "DayC", "DayD", "DayE", "DayF", "DayG"]
    r.record("shortUnchanged", f.shortWeekdaySymbols == short)
    r.record("standaloneUnchanged", f.standaloneWeekdaySymbols == standalone)
}
