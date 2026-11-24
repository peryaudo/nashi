// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_from_locale_keyword(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US@calendar=buddhist")
    f.timeZone = TimeZone(identifier: "UTC")!
    f.dateFormat = "yyyy"
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("isBuddhist", f.calendar?.identifier == .buddhist)
    r.record("year", f.string(from: date))
}
