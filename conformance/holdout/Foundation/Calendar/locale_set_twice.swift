// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_locale_set_twice(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.locale = Locale(identifier: "ja_JP")
    cal.locale = Locale(identifier: "it_IT")
    r.record("identifier", cal.locale?.identifier)
    r.record("monday", cal.weekdaySymbols[1])
}
