// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_veryShortStandaloneWeekdaySymbols_custom_used_in_format(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.veryShortStandaloneWeekdaySymbols = ["Dy1", "Dy2", "Dy3", "Dy4", "Dy5", "Dy6", "Dy7"]
    f.dateFormat = "ccccc"
    let date = Date(timeIntervalSinceReferenceDate: 305566245)  // 2010-09-07T15:30:45Z
    r.record("symbols", f.veryShortStandaloneWeekdaySymbols)
    r.record("string", f.string(from: date))
}
