// SPDX-License-Identifier: Apache-2.0
// U5: the class initializer by abbreviation.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_abbreviation_known(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for input in ["PST", "JST", "EST", "GMT", "UTC"] {
        let zone = NSTimeZone(abbreviation: input)
        let key = input.isEmpty ? "empty" : input
        r.record("\(key).name", zone?.name)
        r.record("\(key).offset", zone?.secondsFromGMT(for: j))
    }
}
