// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_formattingContext_symbol_arrays_per_context(_ r: Recorder) {
    let locale = Locale(identifier: "fr_FR")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let contexts: [(String, Formatter.Context)] = [
        ("unknown", .unknown), ("dynamic", .dynamic), ("standalone", .standalone),
        ("listItem", .listItem), ("beginningOfSentence", .beginningOfSentence),
        ("middleOfSentence", .middleOfSentence),
    ]
    for (name, context) in contexts {
        let f = DateFormatter()
        f.locale = locale
        f.calendar = calendar
        f.timeZone = zone
        f.formattingContext = context
        r.record(name, [
            f.monthSymbols?.first, f.shortMonthSymbols?.first, f.standaloneMonthSymbols?.first,
            f.weekdaySymbols?.first, f.shortWeekdaySymbols?.first, f.quarterSymbols?.first,
        ])
    }
}
