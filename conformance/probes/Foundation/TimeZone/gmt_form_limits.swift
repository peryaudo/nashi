// SPDX-License-Identifier: Apache-2.0
// U2: the 18 hour limit.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_gmt_form_limits(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for input in ["GMT+18", "GMT+1800", "GMT+1801", "GMT+19"] {
        let zone = TimeZone(identifier: input)
        r.record("\(input).identifier", zone?.identifier)
        r.record("\(input).offset", zone?.secondsFromGMT(for: j))
    }
}
