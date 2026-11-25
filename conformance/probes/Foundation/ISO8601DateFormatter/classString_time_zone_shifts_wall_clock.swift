// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_classString_time_zone_shifts_wall_clock(_ r: Recorder) {
    let text = ISO8601DateFormatter.string(
        from: Date(timeIntervalSinceReferenceDate: 487526400),
        timeZone: TimeZone(identifier: "Asia/Tokyo")!,
        formatOptions: [.withInternetDateTime])
    r.record("text", text)
}
