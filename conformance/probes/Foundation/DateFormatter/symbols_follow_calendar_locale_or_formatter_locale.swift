// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_symbols_follow_calendar_locale_or_formatter_locale(_ r: Recorder) {
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "de_DE")
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.calendar = calendar
    f.timeZone = zone
    r.record("firstMonth", f.monthSymbols?.first)
    r.record("firstWeekday", f.weekdaySymbols?.first)
}
