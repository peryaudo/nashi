// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_amSymbol_custom_used_in_parse(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.amSymbol = "ante"
    f.pmSymbol = "post"
    f.dateFormat = "yyyy-MM-dd h:mm a"
    r.record("post", f.date(from: "2001-01-02 3:04 post")?.timeIntervalSinceReferenceDate)
    r.record("ante", f.date(from: "2001-01-02 3:04 ante")?.timeIntervalSinceReferenceDate)
}
