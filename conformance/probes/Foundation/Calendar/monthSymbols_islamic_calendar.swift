// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_monthSymbols_islamic_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .islamicCivil)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    r.record("symbols", cal.monthSymbols)
}
