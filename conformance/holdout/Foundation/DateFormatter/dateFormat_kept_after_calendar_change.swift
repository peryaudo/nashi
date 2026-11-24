// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormat_kept_after_calendar_change(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy MMMM d"
    var buddhist = Calendar(identifier: .buddhist)
    buddhist.locale = locale
    buddhist.timeZone = zone
    f.calendar = buddhist
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("dateFormat", f.dateFormat)
    r.record("string", f.string(from: date))
}
