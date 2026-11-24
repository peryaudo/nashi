// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_static_reference_interval_since_1970(_ r: Recorder) {
    let before = Date().timeIntervalSince1970
    let interval = Date.timeIntervalSinceReferenceDate + Date.timeIntervalBetween1970AndReferenceDate
    let after = Date().timeIntervalSince1970
    r.record("notBefore", interval >= before)
    r.record("notAfter", interval <= after)
}
