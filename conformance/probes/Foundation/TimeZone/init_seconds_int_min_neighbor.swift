// SPDX-License-Identifier: Apache-2.0
// U3: one above the smallest integer.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_seconds_int_min_neighbor(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for seconds in [Int.min + 1] {
        let zone = TimeZone(secondsFromGMT: seconds)
        r.record("min+1.identifier", zone?.identifier)
        r.record("min+1.offset", zone?.secondsFromGMT(for: j))
        r.record("min+1.abbreviation", zone?.abbreviation(for: j))
    }
}
