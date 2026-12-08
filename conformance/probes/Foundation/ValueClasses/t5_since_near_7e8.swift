// SPDX-License-Identifier: Apache-2.0
// T5: timeIntervalSince(_:) of the date 700000000.0000001 since the date 700000000: the value.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t5_since_near_7e8(_ r: Recorder) {
    let a: Double = 700000000.0000001
    let b: Double = 700000000
    let v = NSDate(timeIntervalSinceReferenceDate: a).timeIntervalSince(Date(timeIntervalSinceReferenceDate: b))
    r.record("value", v)
    r.record("exact", v == a - b)
}
