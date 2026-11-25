// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_date_from_hour_twelve_am(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd h:mm a"
    r.record("date", f.date(from: "2010-07-04 12:30 AM")?.timeIntervalSinceReferenceDate)
}
