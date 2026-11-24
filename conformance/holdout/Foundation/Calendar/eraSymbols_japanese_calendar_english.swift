// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_eraSymbols_japanese_calendar_english(_ r: Recorder) {
    var cal = Calendar(identifier: .japanese)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let symbols = cal.eraSymbols
    r.record("count", symbols.count)
    r.record("lastThree", Array(symbols.suffix(3)))
}
