// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_generatesCalendarDates_parse_still_gives_date_in_zone(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "Asia/Tokyo")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy/MM/dd HH:mm:ss"
    f.generatesCalendarDates = true
    r.record("date", f.date(from: "2010/07/04 15:30:45")?.timeIntervalSinceReferenceDate)
}
