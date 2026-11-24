// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_locale_changes_symbols(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let before = cal.monthSymbols.first
    cal.locale = Locale(identifier: "es_ES")
    r.record("before", before)
    r.record("after", cal.monthSymbols.first)
}
