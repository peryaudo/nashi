// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_defaultDate_not_returned_on_failure(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.defaultDate = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    f.dateFormat = "yyyy-MM-dd"
    r.record("date", f.date(from: "nothing")?.timeIntervalSinceReferenceDate)
}
