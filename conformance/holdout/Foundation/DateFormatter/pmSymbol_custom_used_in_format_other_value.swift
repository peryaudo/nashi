// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_pmSymbol_custom_used_in_format_other_value(_ r: Recorder) {
    let locale = Locale(identifier: "en_GB")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.pmSymbol = "nachm."
    f.dateFormat = "hh:mm a"
    let date = Date(timeIntervalSinceReferenceDate: -31632300)  // 1999-12-31T21:15:00Z
    r.record("symbol", f.pmSymbol)
    r.record("string", f.string(from: date))
}
