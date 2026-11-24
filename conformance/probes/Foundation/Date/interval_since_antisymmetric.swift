// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_antisymmetric(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 0.1)
    let b = Date(timeIntervalSinceReferenceDate: 0.7)
    r.record("negated", a.timeIntervalSince(b) == -b.timeIntervalSince(a))
    r.record("forward", b.timeIntervalSince(a))
}
