// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_doesRelativeDateFormatting_distant_date_with_styles(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .medium
    f.timeStyle = .none
    let date = Date(timeIntervalSinceReferenceDate: 129600)  // 2001-01-02T12:00:00Z
    let plain = f.string(from: date)
    f.doesRelativeDateFormatting = true
    r.record("plain", plain)
    r.record("relative", f.string(from: date))
}
