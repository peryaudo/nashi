// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_formatOptions_change_applies_to_next_string(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
    r.record("before", f.string(from: date))
    f.formatOptions = [.withYear, .withDay, .withDashSeparatorInDate]
    r.record("after", f.string(from: date))
}
