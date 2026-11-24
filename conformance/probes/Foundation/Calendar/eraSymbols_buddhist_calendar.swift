// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_eraSymbols_buddhist_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .buddhist)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "th_TH")
    r.record("symbols", cal.eraSymbols)
    r.record("long", cal.longEraSymbols)
}
