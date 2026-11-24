// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_locale_set_after_calendar(_ r: Recorder) {
    let zone = TimeZone(identifier: "UTC")!
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = zone
    let f = DateFormatter()
    f.calendar = gregorian
    f.locale = Locale(identifier: "en_US@calendar=buddhist")
    f.timeZone = zone
    f.dateFormat = "yyyy"
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("isGregorian", f.calendar?.identifier == .gregorian)
    r.record("year", f.string(from: date))
}
