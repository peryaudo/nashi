// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe equal_distinct_with_other_formatOptions, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_equal_distinct_with_other_formatOptions_other_settings(_ r: Recorder) {
    let a = ISO8601DateFormatter()
    a.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    a.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let b = ISO8601DateFormatter()
    b.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    b.formatOptions = [.withFullDate, .withDashSeparatorInDate]
    r.record("equal", a == b)
}
