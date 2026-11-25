// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_classString_week_date(_ r: Recorder) {
    let text = ISO8601DateFormatter.string(
        from: Date(timeIntervalSinceReferenceDate: 487526400),
        timeZone: TimeZone(identifier: "GMT")!,
        formatOptions: [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate])
    r.record("text", text)
}
