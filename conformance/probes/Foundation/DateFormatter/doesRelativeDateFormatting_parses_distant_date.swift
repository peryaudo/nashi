// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_doesRelativeDateFormatting_parses_distant_date(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .medium
    f.timeStyle = .none
    f.doesRelativeDateFormatting = true
    r.record("date", f.date(from: "Jan 2, 2001")?.timeIntervalSinceReferenceDate)
}
