// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_1970_equals_constant_sum(_ r: Recorder) {
    let offset = Date.timeIntervalBetween1970AndReferenceDate
    var allEqual = true
    for interval in [0.0, 0.1, -0.7, 1e9, -1e9, 123456.789] {
        let date = Date(timeIntervalSinceReferenceDate: interval)
        if date.timeIntervalSince1970 != interval + offset { allEqual = false }
    }
    r.record("allEqual", allEqual)
}
