// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_doesRelativeDateFormatting_set_before_dateFormat(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.doesRelativeDateFormatting = true
    f.dateFormat = "yyyy-MM-dd"
    let date = Date(timeIntervalSinceReferenceDate: 129600)  // 2001-01-02T12:00:00Z
    r.record("dateFormat", f.dateFormat)
    r.record("string", f.string(from: date))
}
