// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_twoDigitStartDate_four_digit_pattern_unaffected(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd"
    f.twoDigitStartDate = Date(timeIntervalSinceReferenceDate: -788572800)  // 1976-01-06T00:00:00Z
    r.record("date", f.date(from: "0076-02-14")?.timeIntervalSinceReferenceDate)
}
