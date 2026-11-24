// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_year_widths_small_year(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "y|yy|yyy|yyyy|yyyyy"
    let date = Date(timeIntervalSinceReferenceDate: -2952863450)  // 1907-06-07T08:09:10Z
    r.record("string", f.string(from: date))
}
