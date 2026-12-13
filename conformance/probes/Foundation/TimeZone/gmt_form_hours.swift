// SPDX-License-Identifier: Apache-2.0
// U2: the GMT form with hours.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_gmt_form_hours(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for input in ["GMT+8", "GMT+08", "GMT+0800", "GMT+08:00"] {
        let zone = TimeZone(identifier: input)
        r.record("\(input).identifier", zone?.identifier)
        r.record("\(input).offset", zone?.secondsFromGMT(for: j))
    }
}
