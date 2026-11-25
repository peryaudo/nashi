// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_hash_set_distinct_with_same_settings(_ r: Recorder) {
    let a = ISO8601DateFormatter()
    a.timeZone = TimeZone(identifier: "Europe/Paris")!
    a.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let b = ISO8601DateFormatter()
    b.timeZone = TimeZone(identifier: "Europe/Paris")!
    b.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let set: Set<ISO8601DateFormatter> = [a, b]
    r.record("count", set.count)
    r.record("hashValuesEqual", a.hashValue == b.hashValue)
}
