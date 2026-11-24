// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_time_zone_set_after_formatter_zone_other_zones(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    let f = DateFormatter()
    f.locale = locale
    f.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    f.calendar = calendar
    f.dateFormat = "yyyy-MM-dd HH:mm"
    let date = Date(timeIntervalSinceReferenceDate: -31622401)  // 1999-12-31T23:59:59Z
    r.record("string", f.string(from: date))
    r.record("formatterZone", f.timeZone?.identifier)
    r.record("calendarZone", f.calendar?.timeZone.identifier)
}
