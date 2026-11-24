// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_quarter_widths(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "Q|QQ|QQQ|QQQQ|q|qq|qqq|qqqq"
    let date = Date(timeIntervalSinceReferenceDate: 147773350)  // 2005-09-07T08:09:10Z
    r.record("string", f.string(from: date))
}
