// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_equal_copy(_ r: Recorder) {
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
    r.record("equal", copy.map { $0 == f })
}
