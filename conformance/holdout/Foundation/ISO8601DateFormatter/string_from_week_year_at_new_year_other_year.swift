// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe string_from_week_year_at_new_year, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_week_year_at_new_year_other_year(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 631281600)))  // 2021-01-02T12:00:00Z
}
