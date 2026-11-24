// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_gregorianStartDate_set_get(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.gregorianStartDate = Date(timeIntervalSinceReferenceDate: -7835529600)  // 1752-09-14T00:00:00Z
    r.record("gregorianStartDate", f.gregorianStartDate?.timeIntervalSinceReferenceDate)
}
