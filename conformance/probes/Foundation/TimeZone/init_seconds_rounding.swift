// SPDX-License-Identifier: Apache-2.0
// U3: offsets around a half minute.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_seconds_rounding(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for seconds in [0, 1, 29, 30, 59, 60, 90] {
        let zone = TimeZone(secondsFromGMT: seconds)
        r.record("\(seconds).identifier", zone?.identifier)
        r.record("\(seconds).offset", zone?.secondsFromGMT(for: j))
        r.record("\(seconds).abbreviation", zone?.abbreviation(for: j))
    }
}
