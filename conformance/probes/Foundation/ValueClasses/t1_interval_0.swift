// SPDX-License-Identifier: Apache-2.0
// T1: NSDate(timeIntervalSinceReferenceDate: 0) and the property back: value, and == with the input.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t1_interval_0(_ r: Recorder) {
    let t: Double = 0
    let v = NSDate(timeIntervalSinceReferenceDate: t).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == t)
}
