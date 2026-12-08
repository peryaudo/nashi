// SPDX-License-Identifier: Apache-2.0
// T7: isEqual(_:) of the date -3 against a Date of the same interval passed as Any.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t7_is_equal_date_as_any_other(_ r: Recorder) {
    let d = nd(-3)
    let other: Any? = Date(timeIntervalSinceReferenceDate: -3)
    r.record("equal", d.isEqual(other))
}
