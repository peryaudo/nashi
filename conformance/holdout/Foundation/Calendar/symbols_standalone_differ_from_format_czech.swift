// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_symbols_standalone_differ_from_format_czech(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "cs_CZ")
    r.record("format", cal.monthSymbols[0])
    r.record("standalone", cal.standaloneMonthSymbols[0])
}
