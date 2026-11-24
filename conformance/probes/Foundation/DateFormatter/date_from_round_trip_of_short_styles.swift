// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_date_from_round_trip_of_short_styles(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "America/Chicago")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .short
    f.timeStyle = .short
    let date = Date(timeIntervalSinceReferenceDate: 299950245.75)  // 2010-07-04T15:30:45.75Z
    let text = f.string(from: date)
    r.record("date", f.date(from: text)?.timeIntervalSinceReferenceDate)
}
