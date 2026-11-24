// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_shortStandaloneQuarterSymbols_fr_FR(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "fr_FR")
    r.record("symbols", cal.shortStandaloneQuarterSymbols)
}
