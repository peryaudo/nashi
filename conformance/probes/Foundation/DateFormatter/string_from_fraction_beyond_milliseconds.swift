// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_fraction_beyond_milliseconds(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "ss.SSSS|ss.SSSSSS|ss.SSSSSSSSS"
    // 9/64 is exact in binary and has six decimal digits, so no digit is a rounding artifact.
    let date = Date(timeIntervalSinceReferenceDate: 97445.140625)  // 2001-01-02T03:04:05.140625Z
    r.record("string", f.string(from: date))
}
