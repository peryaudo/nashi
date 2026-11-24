// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_date_from_other_style_text(_ r: Recorder) {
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
    r.record("date", f.date(from: "1/2/01")?.timeIntervalSinceReferenceDate)
}
