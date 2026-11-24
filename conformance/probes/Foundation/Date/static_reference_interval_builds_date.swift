// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_static_reference_interval_builds_date(_ r: Recorder) {
    let before = Date.now
    let date = Date(timeIntervalSinceReferenceDate: Date.timeIntervalSinceReferenceDate)
    let after = Date.now
    r.record("notBefore", date >= before)
    r.record("notAfter", date <= after)
}
