// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_shortStandaloneWeekdaySymbols_de_DE(_ r: Recorder) {
    let locale = Locale(identifier: "de_DE")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    r.record("symbols", f.shortStandaloneWeekdaySymbols)
}
