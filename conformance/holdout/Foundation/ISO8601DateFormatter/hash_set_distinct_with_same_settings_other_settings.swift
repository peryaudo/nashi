// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe hash_set_distinct_with_same_settings, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_hash_set_distinct_with_same_settings_other_settings(_ r: Recorder) {
    let a = ISO8601DateFormatter()
    a.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    a.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let b = ISO8601DateFormatter()
    b.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    b.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let set: Set<ISO8601DateFormatter> = [a, b]
    r.record("count", set.count)
    r.record("hashValuesEqual", a.hashValue == b.hashValue)
}
