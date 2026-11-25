// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_formatOptions_change_applies_to_next_parse(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("before", f.date(from: "2016-06-13")?.timeIntervalSinceReferenceDate)
    f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
    r.record("after", f.date(from: "2016-06-13")?.timeIntervalSinceReferenceDate)
}
