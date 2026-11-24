// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_hour_cycles_in_evening(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "h|hh|H|HH|K|KK|k|kk|a"
    let date = Date(timeIntervalSinceReferenceDate: 169500)  // 2001-01-02T23:05:00Z
    r.record("string", f.string(from: date))
}
