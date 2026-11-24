// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_current_bracketed(_ r: Recorder) {
    let before = Date.timeIntervalSinceReferenceDate
    let date = Date()
    let after = Date.timeIntervalSinceReferenceDate
    r.record("notBefore", date.timeIntervalSinceReferenceDate >= before)
    r.record("notAfter", date.timeIntervalSinceReferenceDate <= after)
}
