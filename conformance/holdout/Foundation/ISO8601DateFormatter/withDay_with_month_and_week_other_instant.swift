// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe withDay_with_month_and_week, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withDay_with_month_and_week_other_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withYear, .withMonth, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 594907200)))  // 2019-11-08T12:00:00Z
}
