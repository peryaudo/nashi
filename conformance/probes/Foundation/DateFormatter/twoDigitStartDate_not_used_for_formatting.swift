// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_twoDigitStartDate_not_used_for_formatting(_ r: Recorder) {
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
    f.dateFormat = "yy-MM-dd"
    let date = Date(timeIntervalSinceReferenceDate: 2366798400)  // 2076-01-01T12:00:00Z
    r.record("string", f.string(from: date))
}
