// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormat_kept_after_calendar_replaced(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "G y MMM d"
    var japanese = Calendar(identifier: .japanese)
    japanese.locale = locale
    japanese.timeZone = zone
    f.calendar = japanese
    let date = Date(timeIntervalSinceReferenceDate: 97445)  // 2001-01-02T03:04:05Z
    r.record("dateFormat", f.dateFormat)
    r.record("string", f.string(from: date))
}
