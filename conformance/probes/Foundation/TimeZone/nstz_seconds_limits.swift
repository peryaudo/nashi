// SPDX-License-Identifier: Apache-2.0
// U5: the largest offsets inside the range.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_seconds_limits(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for seconds in [64799, 64800, -64800] {
        let zone = NSTimeZone(forSecondsFromGMT: seconds)
        r.record("\(seconds).name", zone.name)
        r.record("\(seconds).offset", zone.secondsFromGMT(for: j))
    }
}
