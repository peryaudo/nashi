// SPDX-License-Identifier: Apache-2.0
// T5: timeIntervalSince(_:) of the date 10 since the date 4: the value.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t5_since_10_4(_ r: Recorder) {
    let a: Double = 10
    let b: Double = 4
    let v = NSDate(timeIntervalSinceReferenceDate: a).timeIntervalSince(Date(timeIntervalSinceReferenceDate: b))
    r.record("value", v)
    r.record("exact", v == a - b)
}
