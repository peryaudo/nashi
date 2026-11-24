// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_since_now_zero_bracketed(_ r: Recorder) {
    let before = Date()
    let date = Date(timeIntervalSinceNow: 0)
    let after = Date()
    r.record("notBefore", date >= before)
    r.record("notAfter", date <= after)
}
