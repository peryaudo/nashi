// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_fraction_rounding_per_width(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "ss.S|ss.SS|ss.SSS"
    // Cut off: 5, 56, 567. Rounded to the millisecond and then cut: 5, 56, 568.
    // Rounded at each width: 6, 57, 568.
    let date = Date(timeIntervalSinceReferenceDate: 97445.5678)  // 2001-01-02T03:04:05.5678Z
    r.record("string", f.string(from: date))
}
