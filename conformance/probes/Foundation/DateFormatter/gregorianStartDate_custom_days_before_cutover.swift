// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_gregorianStartDate_custom_days_before_cutover(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    let start = Date(timeIntervalSinceReferenceDate: -7835529600)  // 1752-09-14T00:00:00Z
    f.gregorianStartDate = start
    f.dateFormat = "yyyy-MM-dd"
    r.record("atStart", f.string(from: start))
    r.record("oneSecondBefore", f.string(from: start.addingTimeInterval(-1)))
}
