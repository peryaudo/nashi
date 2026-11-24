// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_now_brackets_init(_ r: Recorder) {
    let before = Date.now
    let date = Date()
    let after = Date.now
    r.record("notBefore", date >= before)
    r.record("notAfter", date <= after)
}
