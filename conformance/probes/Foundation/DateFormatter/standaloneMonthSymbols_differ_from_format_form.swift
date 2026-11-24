// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_standaloneMonthSymbols_differ_from_format_form(_ r: Recorder) {
    let locale = Locale(identifier: "ru_RU")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "d MMMM|LLLL"
    let date = Date(timeIntervalSinceReferenceDate: 289656000)  // 2010-03-07T12:00:00Z
    r.record("string", f.string(from: date))
    r.record("arraysDiffer", f.monthSymbols != f.standaloneMonthSymbols)
}
