// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_hash_set_distinct_with_same_settings(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd"
    let g = DateFormatter()
    g.locale = locale
    g.calendar = calendar
    g.timeZone = zone
    g.dateFormat = "yyyy-MM-dd"
    r.record("count", Set([f, g]).count)
    r.record("hashesEqual", f.hashValue == g.hashValue)
}
