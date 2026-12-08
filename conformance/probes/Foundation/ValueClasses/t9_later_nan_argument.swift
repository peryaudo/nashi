// SPDX-License-Identifier: Apache-2.0
// T9: laterDate(_:) of the date 1 with the date .nan: the interval of the answer. May end the process; alone.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t9_later_nan_argument(_ r: Recorder) {
    let v = nd(1).laterDate(Date(timeIntervalSinceReferenceDate: .nan)).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("is_nan", v.isNaN)
}
