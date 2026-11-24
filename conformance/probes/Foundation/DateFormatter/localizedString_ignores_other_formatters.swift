// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_localizedString_ignores_other_formatters(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    let before = DateFormatter.localizedString(from: date, dateStyle: .long, timeStyle: .medium)
    let other = DateFormatter()
    other.locale = Locale(identifier: "ja_JP")
    other.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    other.dateFormat = "yyyy"
    _ = other.string(from: date)
    let after = DateFormatter.localizedString(from: date, dateStyle: .long, timeStyle: .medium)
    r.record("unchanged", before == after)
}
