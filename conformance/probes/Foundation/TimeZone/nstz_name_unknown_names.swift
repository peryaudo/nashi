// SPDX-License-Identifier: Apache-2.0
// U5: names the class refuses.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_name_unknown_names(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for input in ["", " Asia/Tokyo", "Mars/Olympus", "asia/tokyo"] {
        let zone = NSTimeZone(name: input)
        let key = input.isEmpty ? "empty" : input
        r.record("\(key).name", zone?.name)
        r.record("\(key).offset", zone?.secondsFromGMT(for: j))
    }
}
