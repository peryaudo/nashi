// SPDX-License-Identifier: Apache-2.0
// T7: isEqual(to:) of the date 0 with the date 1e-9.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t7_equal_to_0_1e_9(_ r: Recorder) {
    r.record("equal", nd(0).isEqual(to: Date(timeIntervalSinceReferenceDate: 1e-9)))
}
