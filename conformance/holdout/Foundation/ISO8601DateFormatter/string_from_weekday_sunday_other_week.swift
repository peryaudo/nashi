// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe string_from_weekday_sunday, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_weekday_sunday_other_week(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 595080000)))  // 2019-11-10T12:00:00Z
}
