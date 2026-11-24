// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_twoDigitStartDate_custom_before_start_day(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "MMMM d, yy"
    f.twoDigitStartDate = Date(timeIntervalSinceReferenceDate: -788572800)  // 1976-01-06T00:00:00Z
    r.record("date", f.date(from: "January 1, 76")?.timeIntervalSinceReferenceDate)
}
