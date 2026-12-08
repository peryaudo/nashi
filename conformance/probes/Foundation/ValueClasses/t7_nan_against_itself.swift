// SPDX-License-Identifier: Apache-2.0
// T7: isEqual(_:) and isEqual(to:) of a NaN date against itself. May end the process; alone.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t7_nan_against_itself(_ r: Recorder) {
    let d = nd(.nan)
    r.record("is_equal", d.isEqual(d))
    r.record("is_equal_to", d.isEqual(to: d as Date))
}
