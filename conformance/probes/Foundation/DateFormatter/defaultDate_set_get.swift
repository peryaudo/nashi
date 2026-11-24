// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_defaultDate_set_get(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.defaultDate = Date(timeIntervalSinceReferenceDate: 299950245.5)  // 2010-07-04T15:30:45.5Z
    r.record("defaultDate", f.defaultDate?.timeIntervalSinceReferenceDate)
    f.defaultDate = nil
    r.record("isNilAfterReset", f.defaultDate == nil)
}
