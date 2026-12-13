// SPDX-License-Identifier: Apache-2.0
// U5: the class initializer by name.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_name_regions_and_aliases(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for input in ["America/New_York", "Asia/Tokyo", "Asia/Calcutta", "US/Eastern", "Europe/Kyiv"] {
        let zone = NSTimeZone(name: input)
        let key = input.isEmpty ? "empty" : input
        r.record("\(key).name", zone?.name)
        r.record("\(key).offset", zone?.secondsFromGMT(for: j))
    }
}
