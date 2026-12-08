// SPDX-License-Identifier: Apache-2.0
// T1: NSDate(timeIntervalSinceReferenceDate: 1e15) and the property back: value, and == with the input.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t1_interval_1e15(_ r: Recorder) {
    let t: Double = 1e15
    let v = NSDate(timeIntervalSinceReferenceDate: t).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == t)
}
