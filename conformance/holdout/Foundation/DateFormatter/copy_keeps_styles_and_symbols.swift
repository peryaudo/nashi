// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_copy_keeps_styles_and_symbols(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .long
    f.timeStyle = .short
    f.amSymbol = "ante"
    f.monthSymbols = ["Mo1", "Mo2", "Mo3", "Mo4", "Mo5", "Mo6", "Mo7", "Mo8", "Mo9", "Mo10", "Mo11", "Mo12"]
    let copy = f.copy() as? DateFormatter
    r.record("dateStyleIsLong", copy?.dateStyle == .long)
    r.record("timeStyleIsShort", copy?.timeStyle == .short)
    r.record("amSymbol", copy?.amSymbol)
    r.record("firstMonth", copy?.monthSymbols?.first)
}
