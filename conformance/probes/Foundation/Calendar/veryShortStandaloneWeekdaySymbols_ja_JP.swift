// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_veryShortStandaloneWeekdaySymbols_ja_JP(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "ja_JP")
    r.record("symbols", cal.veryShortStandaloneWeekdaySymbols)
}
