// SPDX-License-Identifier: Apache-2.0
// T9: laterDate(_:) of the date 2 with the date 1: the interval of the answer.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t9_later_2_1(_ r: Recorder) {
    let v = nd(2).laterDate(Date(timeIntervalSinceReferenceDate: 1)).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("is_nan", v.isNaN)
}
