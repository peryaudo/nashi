// SPDX-License-Identifier: Apache-2.0
// U40: one above the smallest integer given to the class initializer.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_seconds_int_min_neighbor(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let zone = NSTimeZone(forSecondsFromGMT: Int.min + 1)
    // The initializer is not failable, so a missing object is only visible as a zero reference.
    let missing = unsafeBitCast(zone, to: Int.self) == 0
    r.record("missing", missing)
    if missing { return }
    r.record("name", zone.name)
    r.record("offset", zone.secondsFromGMT(for: j))
}
