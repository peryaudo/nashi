// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe string_from_ordinal_day_padding, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_ordinal_day_padding_other_days(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withDay, .withDashSeparatorInDate]
    r.record("oneDigit", f.string(from: Date(timeIntervalSinceReferenceDate: 568728000)))  // 2019-01-09T12:00:00Z
    r.record("twoDigits", f.string(from: Date(timeIntervalSinceReferenceDate: 574862400)))  // 2019-03-21T12:00:00Z
}
