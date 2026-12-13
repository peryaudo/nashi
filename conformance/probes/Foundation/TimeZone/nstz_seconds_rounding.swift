// SPDX-License-Identifier: Apache-2.0
// U5: the class initializer by offset.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_seconds_rounding(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for seconds in [0, 29, 30, 3630, 19800, -12600] {
        let zone = NSTimeZone(forSecondsFromGMT: seconds)
        r.record("\(seconds).name", zone.name)
        r.record("\(seconds).offset", zone.secondsFromGMT(for: j))
    }
}
