// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_copy_keeps_custom_symbols(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.pmSymbol = "post"
    f.shortWeekdaySymbols = ["D1", "D2", "D3", "D4", "D5", "D6", "D7"]
    let copy = f.copy() as? DateFormatter
    r.record("pmSymbol", copy?.pmSymbol)
    r.record("firstShortWeekday", copy?.shortWeekdaySymbols?.first)
}
