// SPDX-License-Identifier: Apache-2.0
// T9: laterDate(_:) of the date -10 with the date -20: the interval of the answer.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t9_later_2_1_other(_ r: Recorder) {
    let v = nd(-10).laterDate(Date(timeIntervalSinceReferenceDate: -20)).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("is_nan", v.isNaN)
}
