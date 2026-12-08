// SPDX-License-Identifier: Apache-2.0
// T1: NSDate(timeIntervalSinceReferenceDate: 1e-9) and the property back: value, and == with the input.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t1_interval_1eminus_9(_ r: Recorder) {
    let t: Double = 1e-9
    let v = NSDate(timeIntervalSinceReferenceDate: t).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == t)
}
