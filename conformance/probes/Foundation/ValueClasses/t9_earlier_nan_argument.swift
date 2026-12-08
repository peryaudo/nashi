// SPDX-License-Identifier: Apache-2.0
// T9: earlierDate(_:) of the date 1 with the date .nan: the interval of the answer. May end the process; alone.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_t9_earlier_nan_argument(_ r: Recorder) {
    let v = nd(1).earlierDate(Date(timeIntervalSinceReferenceDate: .nan)).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("is_nan", v.isNaN)
}
