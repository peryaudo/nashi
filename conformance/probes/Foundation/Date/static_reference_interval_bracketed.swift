// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_static_reference_interval_bracketed(_ r: Recorder) {
    let before = Date()
    let interval = Date.timeIntervalSinceReferenceDate
    let after = Date()
    r.record("notBefore", interval >= before.timeIntervalSinceReferenceDate)
    r.record("notAfter", interval <= after.timeIntervalSinceReferenceDate)
}
