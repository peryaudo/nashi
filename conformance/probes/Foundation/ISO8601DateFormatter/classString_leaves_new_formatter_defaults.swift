// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_classString_leaves_new_formatter_defaults(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    _ = ISO8601DateFormatter.string(from: date, timeZone: TimeZone(identifier: "Asia/Tokyo")!, formatOptions: [.withFullDate, .withDashSeparatorInDate])
    let f = ISO8601DateFormatter()
    r.record("zoneOffset", f.timeZone?.secondsFromGMT(for: date))
    r.record("text", f.string(from: date))
}
