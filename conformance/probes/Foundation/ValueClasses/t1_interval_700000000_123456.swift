// SPDX-License-Identifier: Apache-2.0
// T1: NSDate(timeIntervalSinceReferenceDate: 700000000.123456) and the property back: value, and == with the input.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t1_interval_700000000_123456(_ r: Recorder) {
    let t: Double = 700000000.123456
    let v = NSDate(timeIntervalSinceReferenceDate: t).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == t)
}
