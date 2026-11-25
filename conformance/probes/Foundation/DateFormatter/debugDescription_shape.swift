// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_debugDescription_shape(_ r: Recorder) {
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
    let text = f.debugDescription
    let token = String(text.dropFirst().prefix { $0 != ":" && $0 != " " && $0 != ">" })
    r.record("startsWithAngleBracket", text.hasPrefix("<"))
    r.record("classToken", token)
    r.record("namesDateFormatter", text.contains("DateFormatter"))
    r.record("isEmpty", text.isEmpty)
}
