// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_time_zone_set_before_formatter_zone(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    var tokyoCalendar = Calendar(identifier: .gregorian)
    tokyoCalendar.locale = locale
    tokyoCalendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    let f = DateFormatter()
    f.locale = locale
    f.calendar = tokyoCalendar
    f.timeZone = TimeZone(identifier: "America/New_York")!
    f.dateFormat = "yyyy-MM-dd HH:mm"
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("string", f.string(from: date))
    r.record("formatterZone", f.timeZone?.identifier)
    r.record("calendarZone", f.calendar?.timeZone.identifier)
}
