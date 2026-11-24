// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_native_digits_other_locale(_ r: Recorder) {
    let locale = Locale(identifier: "fa_IR")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd HH:mm"
    let date = Date(timeIntervalSinceReferenceDate: 97445)  // 2001-01-02T03:04:05Z
    r.record("string", f.string(from: date))
}
