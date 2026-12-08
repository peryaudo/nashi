// SPDX-License-Identifier: Apache-2.0
// T7: isEqual(_:) of the date 12.5 against nil.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t7_is_equal_nil(_ r: Recorder) {
    let d = nd(12.5)
    let other: Any? = nil
    r.record("equal", d.isEqual(other))
}
