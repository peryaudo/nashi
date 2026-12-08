// SPDX-License-Identifier: Apache-2.0
// K11: NSDate values compare with == and enter a Set without a declaration of the probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k11_nsdate_eq_set(_ r: Recorder) {
    let a = NSDate(timeIntervalSinceReferenceDate: 1)
    let b = NSDate(timeIntervalSinceReferenceDate: 1)
    let s: Set<NSDate> = [a, b]
    r.record("eq", a == b)
    r.record("count", s.count)
}
