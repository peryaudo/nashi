// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_named_zone_negative_offset_with_seconds(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    // The time zone database gives Monrovia an offset of minus 44 min 30 s in 1970.
    f.timeZone = TimeZone(identifier: "Africa/Monrovia")!
    let date = Date(timeIntervalSinceReferenceDate: -965217600)  // 1970-06-01T12:00:00Z
    r.record("zoneOffset", f.timeZone.secondsFromGMT(for: date))
    r.record("text", f.string(from: date))
}
