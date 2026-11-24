// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_islamic_civil_calendar(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .islamicCivil)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "d MMMM y G"
    let date = Date(timeIntervalSinceReferenceDate: 97445)  // 2001-01-02T03:04:05Z
    r.record("string", f.string(from: date))
}
