// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_explicit_beats_locale_keyword(_ r: Recorder) {
    let locale = Locale(identifier: "en_US@calendar=buddhist")
    let zone = TimeZone(identifier: "UTC")!
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.locale = locale
    gregorian.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = gregorian
    f.timeZone = zone
    f.dateFormat = "yyyy"
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("year", f.string(from: date))
}
