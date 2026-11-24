// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_standaloneMonthSymbols_custom_used_in_format_other_values(_ r: Recorder) {
    let locale = Locale(identifier: "en_GB")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.standaloneMonthSymbols = ["MonthA", "MonthB", "MonthC", "MonthD", "MonthE", "MonthF", "MonthG", "MonthH", "MonthI", "MonthJ", "MonthK", "MonthL"]
    f.dateFormat = "LLLL"
    let date = Date(timeIntervalSinceReferenceDate: -31665600)  // 1999-12-31T12:00:00Z
    r.record("symbols", f.standaloneMonthSymbols)
    r.record("string", f.string(from: date))
}
