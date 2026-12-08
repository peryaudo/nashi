// SPDX-License-Identifier: Apache-2.0
// T5: timeIntervalSince(_:) of the date 4 since the date 10: the value.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t5_since_4_10(_ r: Recorder) {
    let a: Double = 4
    let b: Double = 10
    let v = NSDate(timeIntervalSinceReferenceDate: a).timeIntervalSince(Date(timeIntervalSinceReferenceDate: b))
    r.record("value", v)
    r.record("exact", v == a - b)
}
