// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_twoDigitStartDate_set_nil_then_year_50(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.twoDigitStartDate = Date(timeIntervalSinceReferenceDate: -788572800)  // 1976-01-06T00:00:00Z
    f.twoDigitStartDate = nil
    f.dateFormat = "yy-MM-dd"
    r.record("isNil", f.twoDigitStartDate == nil)
    r.record("date", f.date(from: "50-02-14")?.timeIntervalSinceReferenceDate)
}
