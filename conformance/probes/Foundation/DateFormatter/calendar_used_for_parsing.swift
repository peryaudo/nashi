// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_used_for_parsing(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var hebrew = Calendar(identifier: .hebrew)
    hebrew.locale = locale
    hebrew.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = hebrew
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd"
    r.record("date", f.date(from: "5761-04-07")?.timeIntervalSinceReferenceDate)
}
