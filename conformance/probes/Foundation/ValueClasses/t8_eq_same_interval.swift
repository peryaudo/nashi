// SPDX-License-Identifier: Apache-2.0
// T8: == between two NSDate constants of the same interval.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t8_eq_same_interval(_ r: Recorder) {
    let a = nd(99.5)
    let b = nd(99.5)
    r.record("eq", a == b)
}
