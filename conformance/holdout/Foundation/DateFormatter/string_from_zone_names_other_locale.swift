// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_zone_names_other_locale(_ r: Recorder) {
    let locale = Locale(identifier: "fr_FR")
    let zone = TimeZone(identifier: "Europe/Paris")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "z|zzzz|v|vvvv|VV|O|OOOO"
    let date = Date(timeIntervalSinceReferenceDate: 15735845)  // 2001-07-02T03:04:05Z
    r.record("string", f.string(from: date))
}
