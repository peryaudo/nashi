// SPDX-License-Identifier: Apache-2.0
// T3: NSDate(timeIntervalSince1970: 1000000000.75): the reference interval, and whether it equals the input minus the constant.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t3_init_1970_1000000000_75_other(_ r: Recorder) {
    let t: Double = 1000000000.75
    let v = NSDate(timeIntervalSince1970: t).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == t - NSTimeIntervalSince1970)
}
