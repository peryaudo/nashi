// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_doesRelativeDateFormatting_keeps_styles(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .full
    f.timeStyle = .short
    f.doesRelativeDateFormatting = true
    r.record("dateStyleIsFull", f.dateStyle == .full)
    r.record("timeStyleIsShort", f.timeStyle == .short)
}
