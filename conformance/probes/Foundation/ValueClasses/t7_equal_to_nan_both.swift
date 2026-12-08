// SPDX-License-Identifier: Apache-2.0
// T7: isEqual(to:) of the date .nan with the date .nan. May end the process; alone.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t7_equal_to_nan_both(_ r: Recorder) {
    r.record("equal", nd(.nan).isEqual(to: Date(timeIntervalSinceReferenceDate: .nan)))
}
