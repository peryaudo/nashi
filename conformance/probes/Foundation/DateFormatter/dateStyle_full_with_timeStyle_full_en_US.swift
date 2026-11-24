// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateStyle_full_with_timeStyle_full_en_US(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "America/New_York")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .full
    f.timeStyle = .full
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("string", f.string(from: date))
}
