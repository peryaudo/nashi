// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_init_default_matches_documented_pattern(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    let zone = TimeZone(identifier: "GMT")!
    let locale = Locale(identifier: "en_US_POSIX")
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let pattern = DateFormatter()
    pattern.locale = locale
    pattern.calendar = calendar
    pattern.timeZone = zone
    pattern.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZZZZZ"
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    r.record("iso", f.string(from: date))
    r.record("pattern", pattern.string(from: date))
}
