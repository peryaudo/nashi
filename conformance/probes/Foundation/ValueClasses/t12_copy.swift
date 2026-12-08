// SPDX-License-Identifier: Apache-2.0
// T12: copy() of an NSDate: equal to the receiver, same interval.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t12_copy(_ r: Recorder) {
    let d = nd(55.125)
    let c = d.copy()
    r.record("equal", d.isEqual(c))
    r.record("value", (c as? NSDate)?.timeIntervalSinceReferenceDate)
}
