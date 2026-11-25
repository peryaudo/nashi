// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_named_zone_offset_with_seconds(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    // The time zone database gives Kolkata an offset of 5 h 21 min 10 s in 1880.
    f.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    let date = Date(timeIntervalSinceReferenceDate: -3805272000)  // 1880-06-01T12:00:00Z
    r.record("zoneOffset", f.timeZone.secondsFromGMT(for: date))
    r.record("text", f.string(from: date))
}
