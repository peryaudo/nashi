// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_veryShortStandaloneMonthSymbols_de_DE(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "de_DE")
    r.record("symbols", cal.veryShortStandaloneMonthSymbols)
}
