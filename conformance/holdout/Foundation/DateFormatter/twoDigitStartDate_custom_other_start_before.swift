// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_twoDigitStartDate_custom_other_start_before(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yy-MM-dd"
    f.twoDigitStartDate = Date(timeIntervalSinceReferenceDate: -26438400)  // 2000-03-01T00:00:00Z
    r.record("date", f.date(from: "00-02-28")?.timeIntervalSinceReferenceDate)
}
