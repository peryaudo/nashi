// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe classString_date_only_in_zone, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_classString_date_only_in_zone_west(_ r: Recorder) {
    let text = ISO8601DateFormatter.string(
        from: Date(timeIntervalSinceReferenceDate: 594615600),
        timeZone: TimeZone(identifier: "America/Los_Angeles")!,
        formatOptions: [.withFullDate, .withDashSeparatorInDate])
    r.record("text", text)
}
