// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_fraction(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 0.2)
    let b = Date(timeIntervalSinceReferenceDate: 0.9)
    r.record("isDifference", b.timeIntervalSince(a) == 0.9 - 0.2)
    r.record("negated", a.timeIntervalSince(b) == -b.timeIntervalSince(a))
    r.record("backward", a.timeIntervalSince(b))
}
