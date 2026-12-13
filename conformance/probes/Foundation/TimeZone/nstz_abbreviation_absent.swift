// SPDX-License-Identifier: Apache-2.0
// U5: absent abbreviations and GMT forms.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_abbreviation_absent(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for input in ["ZZZ", "pst", "", "GMT+9", "UTC+0530"] {
        let zone = NSTimeZone(abbreviation: input)
        let key = input.isEmpty ? "empty" : input
        r.record("\(key).name", zone?.name)
        r.record("\(key).offset", zone?.secondsFromGMT(for: j))
    }
}
