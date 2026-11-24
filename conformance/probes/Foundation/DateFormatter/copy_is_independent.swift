// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_copy_is_independent(_ r: Recorder) {
    let locale = Locale(identifier: "fr_FR")
    let zone = TimeZone(identifier: "Europe/Paris")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "EEEE d MMMM yyyy HH:mm"
    f.isLenient = true
    let copy = f.copy() as? DateFormatter
    copy?.dateFormat = "yyyy"
    copy?.locale = Locale(identifier: "ja_JP")
    r.record("originalFormat", f.dateFormat)
    r.record("originalLocale", f.locale?.identifier)
    r.record("copyFormat", copy?.dateFormat)
}
