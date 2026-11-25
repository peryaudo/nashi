// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_equal_distinct_with_other_timeZone(_ r: Recorder) {
    let a = ISO8601DateFormatter()
    a.timeZone = TimeZone(identifier: "Europe/Paris")!
    a.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let b = ISO8601DateFormatter()
    b.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    b.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    r.record("equal", a == b)
}
