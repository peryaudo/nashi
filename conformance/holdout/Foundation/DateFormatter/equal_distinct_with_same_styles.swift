// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_equal_distinct_with_same_styles(_ r: Recorder) {
    let locale = Locale(identifier: "ja_JP")
    let zone = TimeZone(identifier: "Asia/Tokyo")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .medium
    f.timeStyle = .short
    let g = DateFormatter()
    g.locale = locale
    g.calendar = calendar
    g.timeZone = zone
    g.dateStyle = .medium
    g.timeStyle = .short
    r.record("equal", f == g)
}
