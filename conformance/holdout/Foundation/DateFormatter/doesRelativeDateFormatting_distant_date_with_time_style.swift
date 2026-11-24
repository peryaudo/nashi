// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_doesRelativeDateFormatting_distant_date_with_time_style(_ r: Recorder) {
    let locale = Locale(identifier: "fr_FR")
    let zone = TimeZone(identifier: "Europe/Paris")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .long
    f.timeStyle = .short
    let date = Date(timeIntervalSinceReferenceDate: -31665600)  // 1999-12-31T12:00:00Z
    let plain = f.string(from: date)
    f.doesRelativeDateFormatting = true
    r.record("plain", plain)
    r.record("relative", f.string(from: date))
}
