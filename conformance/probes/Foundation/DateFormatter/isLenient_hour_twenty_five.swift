// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_isLenient_hour_twenty_five(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd HH:mm"
    f.isLenient = true
    r.record("date", f.date(from: "2001-01-02 25:61")?.timeIntervalSinceReferenceDate)
}
