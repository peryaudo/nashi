// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_locale_resets_default_symbols(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    let english = f.monthSymbols?.first
    f.locale = Locale(identifier: "de_DE")
    r.record("en_US", english)
    r.record("de_DE", f.monthSymbols?.first)
}
