// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_zero_offset_beside_date_formatter_pattern(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    let zone = TimeZone(identifier: "GMT")!
    f.timeZone = zone
    let locale = Locale(identifier: "en_US_POSIX")
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let pattern = DateFormatter()
    pattern.locale = locale
    pattern.calendar = calendar
    pattern.timeZone = zone
    pattern.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZZZZZ"
    let text = "2016-06-13T16:00:00+00:00"
    r.record("iso", f.date(from: text)?.timeIntervalSinceReferenceDate)
    r.record("pattern", pattern.date(from: text)?.timeIntervalSinceReferenceDate)
}
