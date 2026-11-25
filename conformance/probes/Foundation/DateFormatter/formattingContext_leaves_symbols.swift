// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_formattingContext_leaves_symbols(_ r: Recorder) {
    let locale = Locale(identifier: "fr_FR")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    let plain = DateFormatter()
    plain.locale = locale
    plain.calendar = calendar
    plain.timeZone = zone
    f.formattingContext = .beginningOfSentence
    r.record("firstMonthWithoutContext", plain.monthSymbols?.first)
    r.record("firstMonth", f.monthSymbols?.first)
}
