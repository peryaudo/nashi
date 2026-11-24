// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_eraSymbols_custom_after_calendar_change(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.eraSymbols = ["EraA", "EraB"]
    var buddhist = Calendar(identifier: .buddhist)
    buddhist.locale = locale
    buddhist.timeZone = zone
    f.calendar = buddhist
    r.record("symbols", f.eraSymbols)
}
