// SPDX-License-Identifier: Apache-2.0
// U2: malformed forms.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_gmt_form_malformed(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for input in ["GMT+0860", "GMT+", "GMT8", "GMT+08:0", "gmt+8"] {
        let zone = TimeZone(identifier: input)
        r.record("\(input).identifier", zone?.identifier)
        r.record("\(input).offset", zone?.secondsFromGMT(for: j))
    }
}
