// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_defaultDate_supplies_day_for_time_only_parse_in_zone(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "America/Los_Angeles")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.defaultDate = Date(timeIntervalSinceReferenceDate: -31622401)  // 1999-12-31T23:59:59Z
    f.dateFormat = "h:mm a"
    r.record("date", f.date(from: "8:15 PM")?.timeIntervalSinceReferenceDate)
}
