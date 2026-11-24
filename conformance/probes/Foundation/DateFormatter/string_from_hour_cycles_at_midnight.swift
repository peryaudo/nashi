// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_hour_cycles_at_midnight(_ r: Recorder) {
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
    let date = Date(timeIntervalSinceReferenceDate: 88200)  // 2001-01-02T00:30:00Z
    r.record("string", f.string(from: date))
}
