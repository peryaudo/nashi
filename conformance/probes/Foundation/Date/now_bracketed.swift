// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_now_bracketed(_ r: Recorder) {
    let before = Date()
    let now = Date.now
    let after = Date()
    r.record("notBefore", now >= before)
    r.record("notAfter", now <= after)
}
