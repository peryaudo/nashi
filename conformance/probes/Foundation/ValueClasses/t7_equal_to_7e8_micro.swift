// SPDX-License-Identifier: Apache-2.0
// T7: isEqual(to:) of the date 7e8 with the date 7e8 + 1e-6.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t7_equal_to_7e8_micro(_ r: Recorder) {
    r.record("equal", nd(7e8).isEqual(to: Date(timeIntervalSinceReferenceDate: 7e8 + 1e-6)))
}
