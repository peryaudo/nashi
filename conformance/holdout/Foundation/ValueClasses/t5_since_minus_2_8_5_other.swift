// SPDX-License-Identifier: Apache-2.0
// T5: timeIntervalSince(_:) of the date -2 since the date 8.5: the value.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t5_since_minus_2_8_5_other(_ r: Recorder) {
    let a: Double = -2
    let b: Double = 8.5
    let v = NSDate(timeIntervalSinceReferenceDate: a).timeIntervalSince(Date(timeIntervalSinceReferenceDate: b))
    r.record("value", v)
    r.record("exact", v == a - b)
}
