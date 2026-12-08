// SPDX-License-Identifier: Apache-2.0
// T7: isEqual(to:) of the date .infinity with the date .infinity. May end the process; alone.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t7_equal_to_infinity_both(_ r: Recorder) {
    r.record("equal", nd(.infinity).isEqual(to: Date(timeIntervalSinceReferenceDate: .infinity)))
}
