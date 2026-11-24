// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_date_from_round_trip_of_medium_styles(_ r: Recorder) {
    let locale = Locale(identifier: "ja_JP")
    let zone = TimeZone(identifier: "Asia/Tokyo")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .medium
    f.timeStyle = .medium
    let date = Date(timeIntervalSinceReferenceDate: -31622400.5)  // 1999-12-31T23:59:59.5Z
    let text = f.string(from: date)
    r.record("date", f.date(from: text)?.timeIntervalSinceReferenceDate)
}
