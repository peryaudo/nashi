// SPDX-License-Identifier: Apache-2.0
// T5: timeIntervalSince(_:) of the date 33.25 since the date 33.25: the value.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t5_since_itself(_ r: Recorder) {
    let a: Double = 33.25
    let b: Double = 33.25
    let v = NSDate(timeIntervalSinceReferenceDate: a).timeIntervalSince(Date(timeIntervalSinceReferenceDate: b))
    r.record("value", v)
    r.record("exact", v == a - b)
}
