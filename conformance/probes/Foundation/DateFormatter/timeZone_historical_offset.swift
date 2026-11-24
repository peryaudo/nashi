// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_timeZone_historical_offset(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "Europe/Moscow")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd HH:mm Z"
    let summer2012 = Date(timeIntervalSinceReferenceDate: 362836800)  // 2012-07-01T12:00:00Z
    let summer2015 = Date(timeIntervalSinceReferenceDate: 457444800)  // 2015-07-01T12:00:00Z
    r.record("summer2012", f.string(from: summer2012))
    r.record("summer2015", f.string(from: summer2015))
}
