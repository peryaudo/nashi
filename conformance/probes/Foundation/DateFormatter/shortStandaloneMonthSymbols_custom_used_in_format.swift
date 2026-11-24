// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_shortStandaloneMonthSymbols_custom_used_in_format(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.shortStandaloneMonthSymbols = ["Mo1", "Mo2", "Mo3", "Mo4", "Mo5", "Mo6", "Mo7", "Mo8", "Mo9", "Mo10", "Mo11", "Mo12"]
    f.dateFormat = "LLL"
    let date = Date(timeIntervalSinceReferenceDate: 305566245)  // 2010-09-07T15:30:45Z
    r.record("symbols", f.shortStandaloneMonthSymbols)
    r.record("string", f.string(from: date))
}
