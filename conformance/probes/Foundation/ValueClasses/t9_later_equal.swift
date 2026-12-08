// SPDX-License-Identifier: Apache-2.0
// T9: laterDate(_:) of the date 3 with the date 3: the interval of the answer.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t9_later_equal(_ r: Recorder) {
    let v = nd(3).laterDate(Date(timeIntervalSinceReferenceDate: 3)).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("is_nan", v.isNaN)
}
