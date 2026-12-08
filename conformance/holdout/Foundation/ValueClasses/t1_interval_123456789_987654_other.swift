// SPDX-License-Identifier: Apache-2.0
// T1: NSDate(timeIntervalSinceReferenceDate: 123456789.987654) and the property back: value, and == with the input.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t1_interval_123456789_987654_other(_ r: Recorder) {
    let t: Double = 123456789.987654
    let v = NSDate(timeIntervalSinceReferenceDate: t).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == t)
}
