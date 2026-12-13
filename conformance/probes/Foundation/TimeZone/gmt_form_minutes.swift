// SPDX-License-Identifier: Apache-2.0
// U2: the GMT form with minutes.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_gmt_form_minutes(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for input in ["GMT+8:30", "GMT+8.30", "UTC-0330", "GMT+123"] {
        let zone = TimeZone(identifier: input)
        r.record("\(input).identifier", zone?.identifier)
        r.record("\(input).offset", zone?.secondsFromGMT(for: j))
    }
}
