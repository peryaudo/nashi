// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_timeStyle_medium_de_DE(_ r: Recorder) {
    let locale = Locale(identifier: "de_DE")
    let zone = TimeZone(identifier: "Europe/Paris")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .none
    f.timeStyle = .medium
    let date = Date(timeIntervalSinceReferenceDate: -31622401)  // 1999-12-31T23:59:59Z
    r.record("string", f.string(from: date))
}
