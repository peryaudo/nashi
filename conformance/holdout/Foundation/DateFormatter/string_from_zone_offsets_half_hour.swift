// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_zone_offsets_half_hour(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "Asia/Kolkata")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "Z|ZZZZ|ZZZZZ|X|XX|XXX|x|xx|xxx"
    let date = Date(timeIntervalSinceReferenceDate: 97445)  // 2001-01-02T03:04:05Z
    r.record("string", f.string(from: date))
}
