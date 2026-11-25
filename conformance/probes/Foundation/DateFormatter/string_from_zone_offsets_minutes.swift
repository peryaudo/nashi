// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_zone_offsets_minutes(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "Asia/Kathmandu")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "Z|ZZZZ|ZZZZZ|X|XX|XXX|x|xx|xxx"
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z, offset +05:45
    r.record("string", f.string(from: date))
}
