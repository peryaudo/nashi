// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_copy_keeps_settings(_ r: Recorder) {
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
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("isDateFormatter", copy != nil)
    r.record("dateFormat", copy?.dateFormat)
    r.record("locale", copy?.locale?.identifier)
    r.record("timeZone", copy?.timeZone?.identifier)
    r.record("isLenient", copy?.isLenient)
    r.record("sameOutput", copy?.string(from: date) == f.string(from: date))
}
