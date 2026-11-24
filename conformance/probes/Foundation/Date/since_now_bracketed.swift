// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_now_bracketed(_ r: Recorder) {
    let reference = Date(timeIntervalSinceReferenceDate: 0)
    let before = Date.timeIntervalSinceReferenceDate
    let interval = reference.timeIntervalSinceNow
    let after = Date.timeIntervalSinceReferenceDate
    r.record("notAboveNegatedBefore", interval <= -before)
    r.record("notBelowNegatedAfter", interval >= -after)
}
