// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_fraction_truncates_or_rounds(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "ss.S|ss.SS|ss.SSS"
    let date = Date(timeIntervalSinceReferenceDate: 97445.9996)  // 2001-01-02T03:04:05.9996Z
    r.record("string", f.string(from: date))
}
