// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_pmSymbol_custom_used_in_format(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.pmSymbol = "post"
    f.dateFormat = "h a"
    let date = Date(timeIntervalSinceReferenceDate: 305566245)  // 2010-09-07T15:30:45Z
    r.record("symbol", f.pmSymbol)
    r.record("string", f.string(from: date))
}
